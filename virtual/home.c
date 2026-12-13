// Cheshire Virtual uses one fixed-size XRGB8888 scanout and one virtio keyboard.
#include <err.h>
#include <fcntl.h>
#include <linux/fb.h>
#include <linux/input.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>

enum { WIDTH = 1280, HEIGHT = 720, COLS = 3 };
static unsigned int background[HEIGHT][WIDTH], screen[HEIGHT][WIDTH];

static int device(const char *path, int flags)
{
    for (int i = 0; i < 50; i++) {
        int fd = open(path, flags);
        if (fd >= 0)
            return fd;
        usleep(100000);
    }
    err(1, "%s", path);
}

// Artwork files start with the destination rectangle in pixels.
static void overlay(const char *name)
{
    unsigned x, y, w, h;
    FILE *file = fopen(name, "rb");
    if (!file)
        err(1, "%s", name);
    if (fscanf(file, "%u %u %u %u", &x, &y, &w, &h) != 4 || fgetc(file) != '\n' ||
        x >= WIDTH || y >= HEIGHT || w > WIDTH - x || h > HEIGHT - y)
        errx(1, "Invalid rectangle in %s", name);
    for (unsigned row = y; row < y + h; row++)
        if (fread(&screen[row][x], 4, w, file) != w)
            errx(1, "Incomplete artwork in %s", name);
    fclose(file);
}

int main(int argc, char **argv)
{
    int fb = device("/dev/fb0", O_WRONLY);
    if (argc != 2) errx(1, "Usage: home KEYBOARD");
    int keys = device(argv[1], O_RDONLY);
    if (ioctl(keys, EVIOCGRAB, 1))
        err(1, "Grabbing keyboard");
    struct fb_var_screeninfo mode;
    struct fb_fix_screeninfo info;
    if (ioctl(fb, FBIOGET_VSCREENINFO, &mode) || ioctl(fb, FBIOGET_FSCREENINFO, &info))
        err(1, "Framebuffer");
    if (mode.xres != WIDTH || mode.yres != HEIGHT || mode.bits_per_pixel != 32 ||
        info.line_length != WIDTH * 4 || mode.red.offset != 16 || mode.blue.offset != 0)
        errx(1, "Unexpected framebuffer: %ux%u, %u bpp", mode.xres, mode.yres, mode.bits_per_pixel);

    overlay("/art/home");
    memcpy(background, screen, sizeof screen);
    int focus = 0, detail = 0;
    for (;;) {
        char path[32];
        snprintf(path, sizeof path, "/art/%s%d", detail ? "detail" : "focus", focus);
        memcpy(screen, background, sizeof screen);
        overlay(path);
        if (pwrite(fb, screen, sizeof screen, 0) != sizeof screen)
            err(1, "Writing framebuffer");

        struct input_event event;
        do {
            if (read(keys, &event, sizeof event) != sizeof event)
                err(1, "Reading keyboard");
        } while (event.type != EV_KEY || event.value != 1);

        if (event.code == KEY_ESC || event.code == KEY_BACKSPACE)
            detail = 0;
        else if (event.code == KEY_ENTER || event.code == KEY_KPENTER)
            detail = 1;
        else if (!detail) {
            switch (event.code) {
            case KEY_LEFT:  if (focus % COLS) focus--; break;
            case KEY_RIGHT: if (focus % COLS < COLS - 1) focus++; break;
            case KEY_UP:    if (focus >= COLS) focus -= COLS; break;
            case KEY_DOWN:  if (focus < COLS) focus += COLS; break;
            }
        }
    }
}

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <linux/input-event-codes.h>
#include <unistd.h>

#include <wayland-client.h>
#include "westeros-compositor.h"

static void check(bool ok, const char *operation) {
    if (!ok) {
        fprintf(stderr, "Failed: %s\n", operation);
        exit(1);
    }
}

#define CHECK(expr) check((expr), #expr)

static wl_compositor *compositor;
static wl_seat *seat;

static void bindGlobal(void *, wl_registry *r, uint32_t id, const char *name, uint32_t) {
    if (!strcmp(name, "wl_compositor"))
        compositor = (wl_compositor *)wl_registry_bind(r, id, &wl_compositor_interface, 1);
    if (!strcmp(name, "wl_seat"))
        seat = (wl_seat *)wl_registry_bind(r, id, &wl_seat_interface, 1);
}

static void checkInput(WstCompositor *host) {
    auto *d = wl_display_connect("main0");
    CHECK(d);
    auto *r = wl_display_get_registry(d);
    wl_registry_listener globals = {bindGlobal, [](void *, wl_registry *, uint32_t) {}};
    wl_registry_add_listener(r, &globals, nullptr);
    CHECK(wl_display_roundtrip(d) >= 0 && compositor && seat);
    auto *k = wl_seat_get_keyboard(seat);
    int received = 0;
    wl_keyboard_listener keys = {
        [](void *, wl_keyboard *, uint32_t, int fd, uint32_t) { close(fd); },
        [](void *, wl_keyboard *, uint32_t, wl_surface *, wl_array *) {},
        [](void *, wl_keyboard *, uint32_t, wl_surface *) {},
        [](void *p, wl_keyboard *, uint32_t, uint32_t, uint32_t key, uint32_t state) {
            if (state == WL_KEYBOARD_KEY_STATE_PRESSED) *(int *)p = key;
        },
        [](void *, wl_keyboard *, uint32_t, uint32_t, uint32_t, uint32_t, uint32_t) {}
    };
    wl_keyboard_add_listener(k, &keys, &received);
    auto *s = wl_compositor_create_surface(compositor);
    wl_surface_commit(s);
    CHECK(wl_display_roundtrip(d) >= 0);
    // The local host forwards Home. Sky can consume it before this point.
    int codes[] = {KEY_RIGHT, KEY_ENTER, KEY_HOME};
    for (int code : codes) {
        WstCompositorKeyEvent(host, code, WstKeyboard_keyState_depressed, 0);
        WstCompositorKeyEvent(host, code, WstKeyboard_keyState_released, 0);
        while (received != code) CHECK(wl_display_dispatch(d) >= 0);
        printf("received %d\n", code);
    }
    wl_surface_destroy(s);
    wl_keyboard_destroy(k);
    wl_seat_destroy(seat);
    wl_compositor_destroy(compositor);
    wl_registry_destroy(r);
    wl_display_disconnect(d);
    seat = nullptr;
    compositor = nullptr;
}

int main() {
    for (int cycle = 1; cycle <= 2; ++cycle) {
        auto *host = WstCompositorCreate();
        CHECK(host);
        CHECK(WstCompositorSetDisplayName(host, "main0"));
        CHECK(WstCompositorSetIsEmbedded(host, true));
        CHECK(WstCompositorSetOutputSize(host, 1920, 1080));
        CHECK(WstCompositorSetRendererModule(host, "libwesteros_render_embedded.so"));
        if (!WstCompositorStart(host)) {
            fprintf(stderr, "%s\n", WstCompositorGetLastErrorDetail(host));
            return 1;
        }
        checkInput(host);
        WstCompositorStop(host);
        WstCompositorDestroy(host);
        CHECK(!wl_display_connect("main0"));
        printf("cycle %d complete\n", cycle);
    }
}

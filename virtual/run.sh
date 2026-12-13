#!/bin/sh
set -eu
cd "$(dirname "$0")"
case "$#:${1:-}" in
    0:|1:--home)
        if ! command -v qemu-system-arm >/dev/null; then
            echo "Install QEMU first (brew install qemu on macOS) or use --shell." >&2
            exit 1
        fi
        docker build --target home --output type=local,dest=out/home .
        # A late EDID update can blank the first frame on macOS. Pin the guest mode.
        exec qemu-system-arm -machine virt -cpu cortex-a15 -m 256M \
            -global virtio-mmio.force-legacy=false \
            -device virtio-gpu-device,xres=1280,yres=720,edid=off -device virtio-keyboard-device \
            -serial stdio -nic none -no-reboot \
            -kernel out/home/vmlinuz -initrd out/home/initramfs.cpio \
            -append "console=ttyAMA0 quiet panic=1 vt.global_cursor_default=0 consoleblank=0 video=1280x720" ;;
    1:--shell) ;;
    *) echo "Usage: $0 [--shell|--home]" >&2; exit 2 ;;
esac
docker build -t cheshire-virtual:local .
mkdir -p out
docker run --rm --network none cheshire-virtual:local \
    tar -C /image -cf - vmlinuz initramfs.cpio > out/boot.tar
tar -C out -xf out/boot.tar
rm out/boot.tar
exec docker run --rm -it --network none --cap-drop ALL \
    --security-opt=no-new-privileges cheshire-virtual:local

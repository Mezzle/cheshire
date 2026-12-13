FROM debian:bookworm-slim AS build
WORKDIR /tmp
RUN dpkg --add-architecture armhf && apt-get update && \
    apt-get install -y --no-install-recommends cpio && \
    apt-get download busybox-static:armhf linux-image-armmp:armhf && \
    kernel=$(dpkg-deb -f linux-image-armmp_*.deb Depends | cut -d' ' -f1) && \
    apt-get download "$kernel:armhf" && \
    dpkg-deb -x "$kernel"_*.deb linux && \
    dpkg-deb -x busybox-static_*.deb busybox && \
    mkdir /image && cp linux/boot/vmlinuz-* /image/vmlinuz
WORKDIR /rootfs
RUN mkdir bin dev etc proc root sys tmp && \
    cp /tmp/busybox/bin/busybox bin/ && \
    ln -s busybox bin/sh && echo 'NAME="Cheshire Virtual"' > etc/os-release

FROM build AS shell-build
COPY --chmod=755 init /rootfs/init
RUN find . -print0 | cpio --null -o -H newc > /image/initramfs.cpio

FROM debian:bookworm-slim AS shell
RUN apt-get update && apt-get install -y --no-install-recommends qemu-system-arm && \
    rm -rf /var/lib/apt/lists/*
COPY --from=shell-build /image /image
CMD ["qemu-system-arm", "-machine", "virt", "-cpu", "cortex-a15", "-m", "256M", \
     "-display", "none", "-serial", "stdio", "-nic", "none", "-no-reboot", \
     "-kernel", "/image/vmlinuz", "-initrd", "/image/initramfs.cpio", \
     "-append", "console=ttyAMA0 quiet panic=1"]

FROM build AS home-build
RUN apt-get update && apt-get install -y --no-install-recommends \
    kmod gcc-arm-linux-gnueabihf libc6-dev-armhf-cross python3-pil fonts-lato
RUN kernel=$(ls /tmp/linux/lib/modules) && depmod -b /tmp/linux "$kernel" && \
    mkdir drivers && for module in evdev virtio_mmio virtio_input virtio_gpu; do \
        modprobe -d /tmp/linux -S "$kernel" --show-depends "$module" >> /tmp/modules || exit 1; \
    done && awk '$1 == "insmod" && !seen[$2]++ {print $2}' /tmp/modules | while read -r path; do \
        cp "$path" drivers/ && basename "$path" >> drivers/order || exit 1; \
    done
COPY --chmod=755 init /rootfs/init
COPY artwork.py home.c /tmp/
RUN python3 /tmp/artwork.py && \
    arm-linux-gnueabihf-gcc -Wall -Wextra -Os -static -s /tmp/home.c -o bin/home && \
    find . -print0 | cpio --null -o -H newc > /image/initramfs.cpio

FROM scratch AS home
COPY --from=home-build /image/ /

FROM shell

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
COPY init /rootfs/init
RUN mkdir bin dev etc proc root sys tmp && \
    cp /tmp/busybox/bin/busybox bin/ && chmod 755 init && \
    ln -s busybox bin/sh && echo 'NAME="Cheshire Virtual"' > etc/os-release && \
    find . -print0 | cpio --null -o -H newc > /image/initramfs.cpio

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends qemu-system-arm && \
    rm -rf /var/lib/apt/lists/*
COPY --from=build /image /image
CMD ["qemu-system-arm", "-machine", "virt", "-cpu", "cortex-a15", "-m", "256M", \
     "-display", "none", "-serial", "stdio", "-nic", "none", "-no-reboot", \
     "-kernel", "/image/vmlinuz", "-initrd", "/image/initramfs.cpio", \
     "-append", "console=ttyAMA0 quiet panic=1"]

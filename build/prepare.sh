#!/bin/bash
set -euo pipefail
cd /work
echo "d90c49a7ddbd683c234b3d8b4b0702e63905698bd0192e5cb42b5a637cc7feac  /kernel.tgz" | sha256sum -c -
test ! -e git
tar --no-same-owner -xzf /kernel.tgz
cd git
while read -r name strip; do
    [[ "$strip" == -p1 && "$name" != */* ]]
    # Hunk 3 expects a duplicate lock in set_volume. It would match the left channel instead.
    if [[ $name == 0043-tas5825-semaphore-lockup-issue-fix.patch ]]; then
        echo "78b700d1608dc28d0ca2bd573fb0e364b76866d5587b86251b0dfe9363fb2df5  /kit/$name" | sha256sum -c - >&2
        # The right channel already takes the lock. Keep that line as context.
        sed '45,52d;83s|-894,6|-894,7|;87s|^+| |' "/kit/$name"
    else
        cat "/kit/$name"
    fi | patch --batch --forward -p1 || { echo "Failed: $name"; exit 1; }
done < /kit/series
cp /kit/*.dts /kit/*.dtsi arch/arm/boot/dts/amlogic/
export ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-
bash scripts/kconfig/merge_config.sh -m /kit/defconfig /kit/{meson,meson-user-config,systemd,logcat,msync,llama,sky-container-support,bluetooth_qca,ALS,qca6391,vmalloc_debug,zram}.cfg
make olddefconfig

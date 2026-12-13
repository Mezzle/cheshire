#!/bin/bash
set -euo pipefail
bash /scripts/prepare.sh
cd /work/git
bash /scripts/compile.sh amlogic/tm2_revb_t962x3_llama_drm_cad2.dtb \
    drivers/amlogic/efuse/efuse64.o drivers/amlogic/media/vin/tvin/hdmirx/hdmi_rx_drv.o \
    drivers/android/binder.o sound/soc/codecs/amlogic/tas5825.o
arm-linux-gnueabihf-nm drivers/amlogic/efuse/efuse64.o | grep -w efuse_lic0_show
grep -Fx 'CONFIG_ANDROID_BINDER_IPC=y' .config
fdtget -l arch/arm/boot/dts/amlogic/tm2_revb_t962x3_llama_drm_cad2.dtb / >/dev/null
case ${1:-probe} in
    probe) ;;
    v13) bash /scripts/compile.sh amlogic/tm2_revb_t962x3_llama_drm_v13.dtb ;;
    android)
        scripts/config -e AUDIT -e SECURITY_SELINUX
        make ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf- olddefconfig
        grep -Fx 'CONFIG_SECURITY_SELINUX=y' .config
        bash /scripts/compile.sh security/selinux/ drivers/android/binder.o ;;
    kernel|media)
        bash /scripts/compile.sh zImage
        bash /scripts/compile.sh modules
        arm-linux-gnueabihf-readelf -h vmlinux | grep -E 'Class:|Machine:'
        arm-linux-gnueabihf-nm vmlinux > /work/symbols
        for symbol in binder_init efuse_lic0_show hdmirx_probe ldim_dev_as3824_probe tas5825m_i2c_probe; do
            grep -w "$symbol" /work/symbols
        done
        wc -c arch/arm/boot/zImage
        find . -name '*.ko'
        if [[ $1 == media ]]; then bash /scripts/media.sh; fi ;;
    *) echo 'Use probe, v13, android, kernel or media' >&2; exit 2 ;;
esac

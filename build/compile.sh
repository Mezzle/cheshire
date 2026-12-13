#!/bin/bash
set -euo pipefail
cd /work/git
export ARCH=arm CROSS_COMPILE=arm-linux-gnueabihf-
make -j"${JOBS:-8}" HOSTCFLAGS=-fcommon KCFLAGS='-Wno-error -march=armv7-a' KAFLAGS=-march=armv7-a "$@"

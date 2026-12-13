#!/bin/sh
set -eu
cd "$(dirname "$0")"
docker build -t cheshire-virtual:local .
mkdir -p out
docker run --rm --network none cheshire-virtual:local \
    tar -C /image -cf - vmlinuz initramfs.cpio > out/boot.tar
tar -C out -xf out/boot.tar
rm out/boot.tar
exec docker run --rm -it --network none --cap-drop ALL \
    --security-opt=no-new-privileges cheshire-virtual:local

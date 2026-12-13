#!/bin/bash
# Use a fresh, case-sensitive Linux filesystem for each build.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
kit=$(cd "${1:?Supply the extracted linux-meson package directory}" && pwd)
kernel="$kit/linux-meson-4.9.113+gite5908f30e2-r2.tar.gz"
test -f "$kernel" && test -f "$kit/series" || { echo "Incomplete kernel package" >&2; exit 1; }
media=()
if [[ ${2:-probe} == media ]]; then
    folder=$(dirname "$kit")/media-modules-gitb0fa93eba1-r0
    test -f "$folder/series" || { echo "Missing media package" >&2; exit 1; }
    media=(-v "$folder:/work/media-kit:ro")
fi
docker run --rm ${media[@]+"${media[@]}"} --network none --cap-drop ALL --security-opt=no-new-privileges \
    -v "$kit:/kit:ro" -v "$kernel:/kernel.tgz:ro" -v "$here:/scripts:ro" \
    cheshire-kernel:bookworm bash /scripts/check.sh "${2:-probe}"

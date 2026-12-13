#!/bin/bash
set -euo pipefail
cd /work
archive=/work/media-kit/media-modules-gitb0fa93eba1-r0
echo "967aed4c43c16d4fc2bb90a928a6c3b699b999454eb0f472ee579cf6b9abfff3  $archive.tar.gz" | sha256sum -c -
mkdir media
cd media
tar --no-same-owner -xzf "$archive.tar.gz"
cd git
while read -r name strip; do
    [[ "$strip" == -p1 && "$name" != */* ]]
    patch --batch --forward -p1 < "/work/media-kit/$name"
done < /work/media-kit/series
tar -xOzf "$archive-recipe.tar.gz" | awk '/^ +CONFIG_AMLOGIC_MEDIA_[A-Z0-9_]+=[my] / {print $1}' > ../options
mapfile -t options < ../options
[[ ${#options[@]} == 20 ]]
bash /scripts/compile.sh M="$PWD/drivers" "${options[@]}" modules
find drivers -name '*.ko' | sort
# Compare strong imports with exported names, without loading anything.
find drivers -name '*.ko' -print0 | xargs -0 arm-linux-gnueabihf-nm -u |
    awk '$1 == "U" {print $2}' | sort -u > ../required
cut -f2 /work/git/Module.symvers drivers/Module.symvers | sort -u > ../provided
test -s ../required
wc -l ../required
comm -23 ../required ../provided > ../missing
if test -s ../missing; then cat ../missing; exit 1; fi

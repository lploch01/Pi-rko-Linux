#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
version=$(<VERSION)
[[ $version =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "Niepoprawny VERSION: $version" >&2; exit 1; }
mkdir -p out
name=piorko-$version-amd64
container=$(docker run --platform linux/amd64 --rm -d -v "$PWD:/recipe:ro" debian:trixie-slim sleep infinity)
trap 'docker stop -t 1 "$container" >/dev/null' EXIT
for stage in install prepare pack; do
    docker exec "$container" bash "/recipe/$stage.sh"
done
# Write images inside the container, so tool messages never mix with ISO data.
docker exec "$container" grub-mkrescue -o /tmp/piorko.iso /image -- -volid "PIORKO_${version//./}"
docker exec "$container" xorriso -as mkisofs -R -J -V PIORKO_DIAG -o /tmp/narzedzia.iso /recipe/debug/raport.sh
docker cp "$container:/image/live/filesystem.packages" "out/$name.packages"
docker cp "$container:/tmp/piorko.iso" "out/$name.iso.part"
mv "out/$name.iso.part" "out/$name.iso"
(cd out && sha256sum "$name.iso" > "$name.iso.sha256")
docker cp "$container:/tmp/narzedzia.iso" debug/narzedzia.iso.part
mv debug/narzedzia.iso.part debug/narzedzia.iso

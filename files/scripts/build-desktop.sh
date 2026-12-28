#!/usr/bin/env bash
set -euo pipefail

build_dir=$(mktemp -d)
trap 'rm -rf "$build_dir"' EXIT
cd "$build_dir"

download_archive() {
  local url=$1
  local checksum=$2
  local archive=${url##*/}

  curl --fail --silent --show-error --location --retry 3 -o "$archive" "$url"
  printf '%s  %s\n' "$checksum" "$archive" | sha256sum --check
  tar -xf "$archive"
}

# Build Matuwall against Fedora's libraries.
version=0.5.0
download_archive \
  "https://github.com/naurissteins/Matuwall/releases/download/v$version/matuwall-$version.tar.xz" \
  25706b5962e62a35fa9c9af4f81bfc2e114dba6122c486e37aa6436381d80396

meson setup build "matuwall-$version" --buildtype=release --prefix=/usr
meson compile -C build
meson install -C build --destdir /out
install -Dm644 "matuwall-$version/LICENSE" /out/usr/share/licenses/matuwall/LICENSE

# Pixora Dark uses relative symlinks to Pixora.
pixora_revision=4b3ba3616e128a893730d85dcbf0227f61699d0c
download_archive \
  "https://github.com/tsora1603/pixora-icons/archive/$pixora_revision.tar.gz" \
  b1b15d88a632827c6d852f620867b4646d36a52bfdc412978859b74d647ad0f7

cd "pixora-icons-$pixora_revision"
mkdir -p /out/usr/share/icons
cp -a pixora pixora-dark /out/usr/share/icons/
install -Dm644 LICENSE.md /out/usr/share/licenses/pixora/LICENSE.md
install -Dm644 ATTRIBUTION.md /out/usr/share/doc/pixora/ATTRIBUTION.md

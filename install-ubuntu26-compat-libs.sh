#!/bin/bash
# Install Ubuntu 24.04 (Noble) libxml2.so.2 + libicu74 into root/lib64 for hosts
# that only ship libxml2.so.16 / libicu78 (e.g. Ubuntu 26.04).
#
# mesa_clc's bundled LLVM still NEEDs libxml2.so.2; without these, builds fail with:
#   mesa_clc: error while loading shared libraries: libxml2.so.2: cannot open shared object file

set -euo pipefail

REPO_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
LIBS="$REPO_ROOT/root/lib64"
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

MIRROR="${UBUNTU_MIRROR:-http://archive.ubuntu.com/ubuntu}"
LIBXML2_DEB="libxml2_2.9.14+dfsg-1.3ubuntu3_amd64.deb"
LIBICU_DEB="libicu74_74.2-1ubuntu3_amd64.deb"

mkdir -p "$LIBS"
cd "$WORKDIR"

echo "Downloading $LIBXML2_DEB and $LIBICU_DEB ..."
curl -fsSLO "$MIRROR/pool/main/libx/libxml2/$LIBXML2_DEB"
curl -fsSLO "$MIRROR/pool/main/i/icu/$LIBICU_DEB"

dpkg-deb -x "$LIBXML2_DEB" xml2
dpkg-deb -x "$LIBICU_DEB" icu

cp -a xml2/usr/lib/x86_64-linux-gnu/libxml2.so.2* "$LIBS/"
cp -a icu/usr/lib/x86_64-linux-gnu/libicuuc.so.74* "$LIBS/"
cp -a icu/usr/lib/x86_64-linux-gnu/libicudata.so.74* "$LIBS/"

echo "Installed into $LIBS:"
ls -lh "$LIBS"/libxml2.so.2* "$LIBS"/libicuuc.so.74* "$LIBS"/libicudata.so.74*

echo "Verifying mesa_clc ..."
"$REPO_ROOT/mesa_clc" --help >/dev/null
echo "OK: mesa_clc runs with Ubuntu 26.04 compat libs."

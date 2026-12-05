#!/usr/bin/env bash
#
# Rebuilds the bundled macOS Apple Silicon usb4java JNI wrapper:
#
#   src/org/usb4java/darwin-aarch64/libusb4java.dylib
#
# The wrapper is built from the usb4java/libusb4java sources (MIT) against a
# static libusb (LGPL-2.1). Both are downloaded at pinned versions so the
# build is reproducible and the resulting binary runs on macOS 11 or newer.
#
# Requirements:
#   - macOS on Apple Silicon (arm64)
#   - Xcode command line tools (clang, make)
#   - a JDK with JNI headers (JAVA_HOME, or detected with java_home)
#   - curl and tar
#
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$ROOT_DIR/src/org/usb4java/darwin-aarch64"
OUT_FILE="$OUT_DIR/libusb4java.dylib"

# Pinned so builds are reproducible.
LIBUSB4JAVA_URL="https://github.com/usb4java/libusb4java.git"
LIBUSB4JAVA_COMMIT="710bdb3466a68f92ab247ee7e2bf486b1d3840e7"

LIBUSB_VERSION="1.0.30"
LIBUSB_URL="https://github.com/libusb/libusb/releases/download/v${LIBUSB_VERSION}/libusb-${LIBUSB_VERSION}.tar.bz2"
LIBUSB_SHA256="fea36f34f9156400209595e300840767ab1a385ede1dc7ee893015aea9c6dbaf"

# Apple Silicon was introduced with macOS 11. Do not raise this without a
# reason: the bundled binary would then refuse to load on older systems.
MACOS_MIN="11.0"

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  echo "error: this script must run on an Apple Silicon Mac (Darwin/arm64)." >&2
  exit 1
fi

for tool in clang make curl tar shasum; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: required tool not found: $tool" >&2
    exit 1
  fi
done

if [[ -z "${JAVA_HOME:-}" ]]; then
  JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null || true)"
fi
if [[ -z "${JAVA_HOME:-}" || ! -f "$JAVA_HOME/include/jni.h" ]]; then
  echo "error: JAVA_HOME must point to a JDK that contains JNI headers." >&2
  exit 1
fi

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/ps3eye-native.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "Downloading libusb ${LIBUSB_VERSION}..."
curl -fsSL "$LIBUSB_URL" -o "$WORK_DIR/libusb.tar.bz2"
echo "${LIBUSB_SHA256}  $WORK_DIR/libusb.tar.bz2" | shasum -a 256 -c -
tar -xjf "$WORK_DIR/libusb.tar.bz2" -C "$WORK_DIR"

echo "Building static libusb for macOS ${MACOS_MIN}+..."
LIBUSB_SRC="$WORK_DIR/libusb-${LIBUSB_VERSION}"
LIBUSB_PREFIX="$WORK_DIR/libusb-prefix"
(
  cd "$LIBUSB_SRC"
  ./configure --prefix="$LIBUSB_PREFIX" --disable-shared --enable-static \
    CC=clang CFLAGS="-O2 -mmacosx-version-min=${MACOS_MIN}" >/dev/null
  make -j"$(sysctl -n hw.ncpu)" >/dev/null
  make install >/dev/null
)

echo "Cloning usb4java/libusb4java..."
git clone -q "$LIBUSB4JAVA_URL" "$WORK_DIR/libusb4java"
git -C "$WORK_DIR/libusb4java" checkout -q "$LIBUSB4JAVA_COMMIT"

echo "Compiling libusb4java for darwin-aarch64..."
mkdir -p "$OUT_DIR"
clang -dynamiclib -arch arm64 -O2 -fPIC \
  -mmacosx-version-min="$MACOS_MIN" \
  -o "$OUT_FILE" \
  -I"$JAVA_HOME/include" \
  -I"$JAVA_HOME/include/darwin" \
  -I"$LIBUSB_PREFIX/include/libusb-1.0" \
  "$WORK_DIR"/libusb4java/src/*.c \
  "$LIBUSB_PREFIX/lib/libusb-1.0.a" \
  -framework IOKit \
  -framework CoreFoundation \
  -framework Security

echo "Built $OUT_FILE"
vtool -show-build "$OUT_FILE" | grep -E 'platform|minos|sdk'
shasum -a 256 "$OUT_FILE"

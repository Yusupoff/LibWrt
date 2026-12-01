#!/bin/bash
#
# Build script: LiBwrt (OpenWrt NSS fork) firmware for Xiaomi Redmi AX5 (IPQ6018)
#
# Usage:  ./build_ax5.sh [--clean] [--jobs N]
#
set -e

TOPDIR="$(cd "$(dirname "$0")" && pwd)"
cd "$TOPDIR"

JOBS="$(nproc)"
DO_CLEAN=0

while [ $# -gt 0 ]; do
	case "$1" in
		--clean)  DO_CLEAN=1; shift ;;
		-j|--jobs) JOBS="$2"; shift 2 ;;
		*) echo "Unknown option: $1"; exit 1 ;;
	esac
done

# Never build as root (OpenWrt refuses it)
if [ "$(id -u)" = "0" ]; then
	echo "ERROR: do not build as root. Use a normal user account." >&2
	exit 1
fi

echo "===> [1/6] Syncing feeds"
# feeds.conf includes the AmneziaWG feed (Slava-Shchipunov/awg-openwrt)
if [ ! -f feeds.conf ]; then
	cp feeds.conf.default feeds.conf
fi
./scripts/feeds update -a
./scripts/feeds install -a

echo "===> [2/6] Applying Redmi AX5 configuration"
./scripts/ax5_config.sh

echo "===> [3/6] Expanding configuration"
make defconfig

if [ "$DO_CLEAN" = "1" ]; then
	echo "===> [*] Cleaning previous build"
	make clean
fi

echo "===> [4/6] Downloading sources"
make download -j"$JOBS" || true

echo "===> [5/6] Building firmware (jobs=$JOBS)"
make -j"$JOBS" V=s

echo "===> [6/6] Build finished"
echo ""
echo "Firmware images:"
ls -la bin/targets/qualcommax/ipq60xx/ | grep -i ax5 || true
echo ""
echo "AmneziaWG packages:"
find bin/ -name '*amneziawg*' -o -name '*amnezia*' 2>/dev/null | sort
echo ""
echo "Checksums:"
( cd bin/targets/qualcommax/ipq60xx && sha256sum -c sha256sums 2>&1 | grep -i ax5 )

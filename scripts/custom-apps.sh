#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Pull custom plugins/themes not present in the default iStoreOS feeds.
# Run from the build root after `scripts/feeds install -a`, before `make defconfig`.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

PKG_DIR="package/custom"
mkdir -p "$PKG_DIR"

clone() { # clone <url> <dir> [branch]
	local url="$1" dir="$2" br="${3:-}" i
	# mktemp -d creates an EMPTY dir: a mere -d test would wrongly "skip" it
	# and git clone would never run. Only skip a non-empty checkout.
	if [ -d "$dir" ] && [ -n "$(ls -A "$dir" 2>/dev/null)" ]; then
		echo "skip existing non-empty $dir"
		return 0
	fi
	rm -rf "$dir"
	for i in 1 2 3; do
		if [ -n "$br" ]; then
			git clone --depth 1 -b "$br" "$url" "$dir" && return 0
		else
			git clone --depth 1 "$url" "$dir" && return 0
		fi
		echo "clone attempt $i failed for $url, retrying..." >&2
		rm -rf "$dir"
		sleep 2
	done
	return 1
}

# --- PassWall ---
# Only the luci-app-passwall subdir; cores (xray-core/sing-box) come from feeds.
PW_TMP="$(mktemp -d)"
if clone https://github.com/Openwrt-Passwall/openwrt-passwall "$PW_TMP" main && \
   [ -f "$PW_TMP/luci-app-passwall/Makefile" ]; then
	rm -rf "$PKG_DIR/luci-app-passwall"
	cp -r "$PW_TMP/luci-app-passwall" "$PKG_DIR/"
	echo "OK: luci-app-passwall"
else
	echo "::error::failed to fetch luci-app-passwall" >&2
	exit 1
fi
rm -rf "$PW_TMP"

# --- 7Dollar theme (Makefile at repo root) ---
D7_TMP="$(mktemp -d)"
if clone https://github.com/itsmaiGe/luci-theme-7dollar "$D7_TMP" main && \
   [ -f "$D7_TMP/Makefile" ]; then
	rm -rf "$PKG_DIR/luci-theme-7dollar"
	cp -r "$D7_TMP" "$PKG_DIR/luci-theme-7dollar"
	echo "OK: luci-theme-7dollar"
else
	echo "::error::failed to fetch luci-theme-7dollar" >&2
	exit 1
fi
rm -rf "$D7_TMP"

# --- Vantage theme (Makefile in luci-theme-vantage/ subdir) ---
VG_TMP="$(mktemp -d)"
if clone https://github.com/anothaDev/luci-theme-vantage "$VG_TMP" main && \
   [ -f "$VG_TMP/luci-theme-vantage/Makefile" ]; then
	rm -rf "$PKG_DIR/luci-theme-vantage"
	cp -r "$VG_TMP/luci-theme-vantage" "$PKG_DIR/"
	echo "OK: luci-theme-vantage"
else
	echo "::error::failed to fetch luci-theme-vantage" >&2
	exit 1
fi
rm -rf "$VG_TMP"

echo "custom apps ready in $PKG_DIR"

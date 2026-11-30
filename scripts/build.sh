#!/bin/sh
set -eu
HERE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TREE=${TREE:-$HERE/../openwrt-rt-ac3200}
REF=${REF:-v25.12.6}
CFG=${CFG:-$HERE/config/diffconfig.ac3200}

if [ ! -d "$TREE/.git" ]; then
	git clone --depth 1 --branch "$REF" https://github.com/openwrt/openwrt.git "$TREE"
fi
cd "$TREE"
if ! git rev-parse --verify "$REF^{commit}" >/dev/null 2>&1; then
	git fetch --depth 1 origin "refs/tags/$REF"
fi
git checkout -q "$REF"

./scripts/feeds update -a
./scripts/feeds install -a
rm -f package/feeds/luci/luci-app-weechat

if ! grep -q -- '--no-same-owner' include/unpack.mk; then
	git apply "$HERE/patches/0001-unpack-no-same-owner.patch"
fi

PATCH="$HERE/patches/luci-footer-badge.patch"
if git -C feeds/luci apply --check "$PATCH" >/dev/null 2>&1; then
	git -C feeds/luci apply "$PATCH"
elif git -C feeds/luci apply --check -R "$PATCH" >/dev/null 2>&1; then
	echo "LuCI footer patch already applied"
else
	echo "LuCI footer patch failed to apply cleanly" >&2
	exit 1
fi

rm -rf files
cp -a "$HERE/files" files
rm -rf package/rtac3200-ledchase
cp -a "$HERE/package/rtac3200-ledchase" package/

cp "$CFG" .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig
ROOTFS=$(find build_dir -maxdepth 2 -path '*/root-bcm53xx' -type d 2>/dev/null | head -1 || true)
if [ -n "$ROOTFS" ]; then
	rm -f "$ROOTFS/etc/config/nextdns" "$ROOTFS/etc/config/smartdns" \
		"$ROOTFS/etc/config/cloudflared" "$ROOTFS/etc/config/https-dns-proxy" 2>/dev/null || true
	for f in "$ROOTFS/etc/rc.d/"*nextdns* "$ROOTFS/etc/rc.d/"*smartdns* \
		"$ROOTFS/etc/rc.d/"*cloudflared* "$ROOTFS/etc/rc.d/"*https-dns-proxy*; do
		[ -e "$f" ] && rm -f "$f" || true
	done
fi
if [ "${PREPARE_ONLY:-0}" = "1" ]; then
	echo "prepared tree at $TREE"
	exit 0
fi
FORCE_UNSAFE_CONFIGURE=1 make -j"$(nproc)"

ART=bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx
test -f "$ART"
python3 - "$ART" <<'PY'
import sys
p = sys.argv[1]
d = open(p, "rb").read()
assert b"RT-AC3200" in d[-256:], "RT-AC3200 product ID not found"
print(f"artifact={p} size={len(d)} productid=RT-AC3200")
PY
sha256sum "$ART"

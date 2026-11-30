# Reproducible Build — ASUS RT-AC3200

This document describes how to reproducibly build the OpenWrt 25.12 image for the ASUS RT-AC3200 from source.

## Build Environment

- Host OS: Debian 12 or Ubuntu 22.04+
- Architecture: x86_64
- Disk: ~40 GB free
- RAM: 4+ GB
- CPU: 4+ cores recommended (12 cores for parallel build)

## Build Dependencies

```sh
sudo apt install build-essential flex bison g++ gawk gettext rsync swig unzip \
  zlib1g-dev libncurses-dev libssl-dev python3-setuptools file wget libelf-dev
```

## Build Steps

### 1. Clone OpenWrt Source

```sh
git clone https://github.com/openwrt/openwrt.git -b openwrt-25.12
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
```

> Note: `git.openwrt.org` is no longer reachable (returns 404/502). Use the GitHub mirror `https://github.com/openwrt/openwrt.git`.

### 2. Copy Device Configuration

```sh
cp /root/projects/rt-ac3200-openwrt/config/diffconfig.ac3200 .config
make defconfig
```

The config targets `asus_rt-ac3200` on `bcm53xx/generic` with Linux kernel 6.12 (stable OpenWrt 25.12/v25.12.6).

### 3. Apply Baked First-Boot Config

The `files/` directory contains the baked-in configuration that is copied into the rootfs during build:

```sh
cp -a /root/projects/rt-ac3200-openwrt/files/. files/
```

This includes:
- `etc/uci-defaults/` — First-boot UCI configuration scripts (network, Wi-Fi, AdGuard, etc.)
- `etc/config/` — UCI config files
- `www/` — Web files served by uhttpd
- `usr/` — Binaries and scripts

### 4. Build

```sh
make -j$(nproc)
```

Or explicitly with 12 cores:
```sh
make -j12
```

### 5. Output Artifact

The built image is at:
```
bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx
```

Verify the image:
```sh
sha256sum bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx
```

### 6. Verify Baked Files

Extract the rootfs to confirm baked files are present:
```sh
staging_dir/host/bin/unsquashfs4 \
  build_dir/target-*/linux-bcm53xx_generic/root.squashfs
unsquashfs -l squashfs-root | grep -E 'etc/uci-defaults|www/rtac3200'
```

## Build Quirks

### tar Ownership (Root-owned Hosts)

If the build host's filesystem refuses `chown` to foreign UIDs (some VMs answer `EINVAL`), unpacking tarballs fails with "Cannot change ownership … Invalid argument". Fix in `include/unpack.mk`:

```make
TAR_CMD=$(HOST_TAR) -C $(1)/.. --no-same-owner $(TAR_OPTIONS)
```

### ip-full vs ip-tiny

`pbr` requires `ip-full`. Do not select `ip-tiny` alongside it. The config uses `CONFIG_PACKAGE_ip-full=y`.

## Flashing the Built Image

See `docs/flash-guide.md` for the complete flashing procedure using ASUS recovery mode.

## Reproducibility Notes

- The build uses OpenWrt v25.12.6 from GitHub (not `git.openwrt.org`, which is no longer reachable).
- Package versions are pinned by the OpenWrt 25.12 branch feed snapshots.
- The `.config` file is the source of truth for package selection.
- Rebuilding with the same `.config` and same OpenWrt commit produces the same package set.
- Binary reproducibility (bit-for-bit identical images) is not guaranteed due to build timestamps and paths, but the functional result is identical.

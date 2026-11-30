# Building this image

## Host
Debian 12 / Ubuntu 22.04+ with: `build-essential flex bison g++ gawk gettext rsync swig unzip
zlib1g-dev libncurses-dev libssl-dev python3-setuptools file wget libelf-dev`.
Running as root requires `FORCE_UNSAFE_CONFIGURE=1`.
`libc6-i386` / `libstdc++6:i386` are *not* needed for OpenWrt (they were only for the D-Link SDK).

## Tree
```sh
git clone https://github.com/openwrt/openwrt.git -b openwrt-25.12
cd openwrt
./scripts/feeds update -a
./scripts/feeds install -a
```
> Link check 2026-11-29: `git.openwrt.org/openwrt/openwrt.git` returned 404; the GitHub mirror returned 200. Use the GitHub URL above until the git.openwrt.org mirror is confirmed restored.

## Config generation
There is no prebuilt `config/config.ac3200` in this repo. Generate one from the package list below:
```sh
cp config/diffconfig.ac3200 .config
FORCE_UNSAFE_CONFIGURE=1 make defconfig
```
Then review with `make menuconfig` before building.

> Kernel version note: stable OpenWrt 25.12 / v25.12.6 uses Linux **6.12** for `bcm53xx`. The AC68U/R7000 b43-next snapshot trees use a different 6.18 tree; do not mix that kernel assumption into this stable AC3200 build. Verify with `make kernelversion` and `CONFIG_LINUX_6_12=y`.

## Config
Start from **target bcm53xx / subtarget generic / device asus_rt-ac3200**, then select:

```
# core
luci luci-ssl luci-app-firewall luci-app-package-manager
# VPN / remote
tailscale luci-app-tailscale-community kmod-wireguard wireguard-tools luci-proto-wireguard
openvpn-openssl luci-app-openvpn ocserv luci-app-ocserv
ddns-scripts luci-app-ddns luci-app-acme
# QoS
sqm-scripts luci-app-sqm
# DNS / adblock
adguardhome luci-app-adguardhome
# stats / UI
luci-app-statistics collectd-mod-disk collectd-mod-sensors collectd-mod-processes
luci-app-nlbwmon luci-app-vnstat2 luci-app-wifihistory luci-app-ttyd
speedtest-go
# storage / SMB / USB
kmod-usb-storage block-mount luci-app-filemanager kmod-fs-ext4 kmod-fs-ntfs3 kmod-fs-exfat
ksmbd-server luci-app-ksmbd smartmontools
# SIM / LTE
kmod-usb-net-cdc-mbim kmod-usb-serial-option usb-modeswitch
# reliability / control
banip luci-app-banip watchcat luci-app-watchcat luci-app-wifischedule lldpd luci-app-lldpd
mwan3 luci-app-mwan3 pbr luci-app-pbr ip-full luci-app-email luci-app-udpxy udpxy
luci-app-wol luci-app-upnp luci-app-commands
# extras
mosquitto-ssl luci-app-mosquitto ustreamer luci-app-ustreamer nut luci-app-nut
dump1090 luci-app-dump1090 htop curl wget-ssl ca-bundle ppp-mod-pppoe luci-proto-ppp
```

Two traps that cost build cycles:
* **`ip-full` vs `ip-tiny`** — `pbr` needs `ip-full`; do not also select `ip-tiny`.
* **`snmpd-ssl` vs `snmpd-nossl`** — both provide the virtual `snmpd`; selecting a variant *and*
  `luci-app-snmpd` pulls the other one → apk conflict. (SNMP is left out of the shipped build.)

## Baked first-boot config
`files/` in the tree root is copied into the rootfs:

| repo file | target path | purpose |
|---|---|---|
| `files/etc/uci-defaults/89-uhttpd-luci.sh` | `/etc/uci-defaults/89-uhttpd-luci.sh` | ensure LuCI ucode dispatcher |
| `files/etc/uci-defaults/91-branding.sh` | `/etc/uci-defaults/91-branding.sh` | project version/model branding |
| `files/etc/uci-defaults/94-tether.sh` | `/etc/uci-defaults/94-tether.sh` | USB tethering interface |
| `files/etc/uci-defaults/95-theme.sh` | `/etc/uci-defaults/95-theme.sh` | pin compatible LuCI theme |
| `files/etc/uci-defaults/99-wifi.sh` | `/etc/uci-defaults/99-wifi.sh` | SSIDs, channels, country |
| `files/etc/uci-defaults/98-ap-mode.sh` | `/etc/uci-defaults/98-ap-mode.sh` | router mode LAN 192.168.1.1/24, DHCP on, WAN DHCP, DNS chain |
| `files/etc/uci-defaults/97-adguard.sh` | `/etc/uci-defaults/97-adguard.sh` | fix AdGuard ownership |
| `files/etc/uci-defaults/96-rootpass.sh` | `/etc/uci-defaults/96-rootpass.sh` | root password |
| `files/etc/adguardhome/adguardhome.yaml` | `/etc/adguardhome/adguardhome.yaml` | pre-configured AdGuard |
| `files/etc/config/luci` | `/etc/config/luci` | LuCI theme/custom commands |
| `files/etc/config/luci_statistics` | `/etc/config/luci_statistics` | collectd graphs |
| `files/etc/config/system` | `/etc/config/system` | hostname/timezone/LEDs |
| `files/etc/config/tailscale` | `/etc/config/tailscale` | tailscaled (nftables) |
| `files/etc/config/fstab` | `/etc/config/fstab` | USB automount |
| `files/etc/config/logd` | `/etc/config/logd` | 256 KB RAM log cap |
| `files/etc/config/vnstat` | `/etc/config/vnstat` | vnstat interfaces |
| `files/root/usb-overlay.sh` | `/root/usb-overlay.sh` | one-command extroot |
| `files/www/rtac3200.html` | `/www/rtac3200.html` | static project page (compatibility) |
| `files/www/luci-static/resources/view/rtac3200.js` | `/www/luci-static/resources/view/rtac3200.js` | authenticated LuCI project page |
| `files/usr/share/luci/menu.d/luci-app-rtac3200.json` | `/usr/share/luci/menu.d/luci-app-rtac3200.json` | LuCI menu entry |
| `files/usr/share/rpcd/acl.d/luci-app-rtac3200.json` | `/usr/share/rpcd/acl.d/luci-app-rtac3200.json` | LuCI ACL |
| `patches/luci-footer-badge.patch` | applied to LuCI source | project badge in LuCI footer |
| `package/rtac3200-ledchase/` | `/usr/bin/ledchase` | LED sweep helper (built from source) |

Helper scripts: `scripts/build.sh` accepts `CFG=` (default `config/config.ac3200`), `scripts/screenshots.sh` captures comparable README images.

## Host quirk: tar ownership
If the build host's filesystem refuses `chown` to foreign uids (some VMs answer `EINVAL`), unpacking
tarballs owned by other uids fails with *"Cannot change ownership … Invalid argument"*. Fix in
`include/unpack.mk`:
```make
TAR_CMD=$(HOST_TAR) -C $(1)/.. --no-same-owner $(TAR_OPTIONS)
```
(The env var `TAR_OPTIONS` is unexported by the top-level makefile, so the patch is the reliable way.)

## Build & verify
```sh
make -j$(nproc) V=s
# artifact: bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx
python3 - <<'PY'
d=open('bin/targets/bcm53xx/generic/openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx','rb').read()
print('size', len(d), 'productid', d[-64:][:16])   # must contain b'RT-AC3200'
PY
```
Extract `root.squashfs` from `build_dir/target-*/linux-bcm53xx_generic/` with
`staging_dir/host/bin/unsquashfs4` to confirm the baked files are inside the image.

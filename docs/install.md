# Installing OpenWrt on ASUS RT-AC3200

This document describes how to flash OpenWrt 25.12 onto the ASUS RT-AC3200 (BCM4709A0, 3× BCM43602).

## Prerequisites

- ASUS RT-AC3200 router (any hardware revision)
- A computer with an Ethernet port
- An Ethernet cable
- The OpenWrt `.trx` image file (built from this repo or downloaded from Releases)
- The ASUS Factory Restore utility (Windows) or a TFTP client (Linux/macOS)

## Flashing Overview

The stock ASUS web UI and Asuswrt-Merlin web UI only accept **ASUS-signed** firmware images. OpenWrt images are not signed, so they are rejected by the stock web UI with "Invalid Firmware Upload". You must use **ASUS Recovery Mode** (also called CFE recovery mode), which performs no signature check.

## Step 1: Enter Recovery Mode

1. Power off the router completely.
2. Unplug the DC power jack.
3. Press and hold the **Reset** button with a paperclip.
4. Plug the DC jack back in **while still holding Reset**.
5. Keep holding Reset until the **Power LED starts blinking slowly** (about 5–10 seconds).
6. Release the Reset button.
7. The CFE bootloader is now active at `192.168.1.1`.

## Step 2: Configure Your Computer

Set a static IP on your computer's Ethernet adapter:

- IP address: `192.168.1.10/24`
- Gateway: `192.168.1.1`
- No DNS needed

Connect your computer directly to one of the router's **LAN ports** (not the WAN port).

> **Warning:** Do not leave the router connected to your main LAN while in recovery mode. The router takes `192.168.1.1`, which may conflict with your main gateway and cause network disruption.

## Step 3: Flash the Image

### Option A: ASUS Firmware Restoration (Windows)

1. Download the ASUS Firmware Restoration utility from the [ASUS RT-AC3200 support page](https://www.asus.com/us/supportonly/rt-ac3200/helpdesk_download/).
2. Run the utility as administrator.
3. Select the OpenWrt `.trx` image file.
4. Click **Upload**. The utility finds the router at `192.168.1.1` and flashes the image.
5. Wait for the upload and reboot to complete (several minutes).

### Option B: TFTP (Linux/macOS)

1. Start a TFTP server on `192.168.1.10` serving the `.trx` file.
2. From your computer:
   ```sh
   curl -T openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx tftp://192.168.1.1/
   ```
   Or:
   ```sh
   tftp 192.168.1.1
   tftp> binary
   tftp> put openwrt-bcm53xx-generic-asus_rt-ac3200-squashfs.trx
   tftp> quit
   ```

## Step 4: First Boot

1. Wait 5–10 minutes for the flash and first boot to complete.
2. The router reboots into OpenWrt.
3. The default LAN address is `192.168.1.1/24` with the DHCP server **enabled**.
4. Set your computer to DHCP. It should get an address in `192.168.1.0/24`.
5. Connect to LuCI at `http://192.168.1.1`.
6. Log in as `root` with password `ac3200-admin`.
7. **Immediately change the password** via `passwd` (SSH) or LuCI → System → Administration.

## Step 5: First-time checks

This build turns all three radios on during first boot. You should see these Wi-Fi networks after a
few minutes:

- `AC3200-2G` (2.4 GHz, channel 1)
- `AC3200-5G` (5 GHz, channel 36)
- `AC3200-5G-2` (5 GHz, channel 44)

All three use WPA2 with password `ac3200-change-me-now`. Change the password after the first login.
If you ever turn Wi-Fi off, bring it back with:

```sh
ssh root@192.168.1.1
# Password: ac3200-admin
wifi-radio on
```

The built-in status page at `http://192.168.1.1/rtac3200.html` shows live temperature, load, RAM,
uptime and connected clients. LuCI is still available at `http://192.168.1.1/`.

## Returning to Stock ASUS Firmware

Use the same recovery mode procedure with the ASUS stock firmware file (`RT-AC3200_384.13_10.trx` or later Asuswrt-Merlin build).

> **Never use 30-30-30 on this board.** Broadcom ARM routers do not need it and it can cause issues.

## NVRAM Backup

Before flashing OpenWrt, back up your stock NVRAM if you ever plan to return to stock firmware:
- From the stock ASUS web UI: Tools → NVRAM Backup
- Or via SSH on stock firmware: `nvram get > nvram-backup.txt`

Store the backup safely. It contains your calibration data and MAC addresses.

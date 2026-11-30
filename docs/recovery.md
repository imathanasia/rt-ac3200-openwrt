# Recovery — ASUS RT-AC3200

The RT-AC3200 is difficult to brick permanently because the CFE bootloader resides in a protected boot partition and always provides a recovery mode.

## Recovery Modes

### CFE Recovery Mode (Web/TFTP)

This is the primary recovery method. No serial console is required.

1. Power off the router.
2. Hold **Reset**, power on, keep holding until the Power LED blinks slowly (~5–10 s).
3. Release Reset. The CFE bootloader is active at `192.168.1.1`.
4. Flash a known-good image via ASUS Firmware Restoration or TFTP (see `docs/install.md`).
5. Wait for the reboot to complete.

### If the Router Appears Dead After Flashing

The router is very likely still in CFE recovery mode. Re-enter it (power off, hold Reset while powering on) and flash again.

Do **not** panic — a bad flash on the RT-AC3200 almost never kills the device because CFE lives in a separate protected partition.

## Backing Up NVRAM

Before flashing any new firmware, back up your stock NVRAM:

From the stock ASUS web UI:
1. Go to Tools → NVRAM Backup.
2. Download the backup file.
3. Store it safely — it contains your MAC addresses, calibration data, and board information.

From stock firmware via SSH:
```sh
nvram get > nvram-backup.txt
```

## If Wireless Does Not Come Up

The RT-AC3200 uses `brcmfmac` for the BCM43602 radios. The driver requires `brcmfmac43602-pcie.bin` firmware and optionally `brcmfmac43602-pcie.clm_blob` and `brcmfmac43602-pcie.txt` (NVRAM regulatory file).

Symptoms of missing firmware:
- Radios do not appear at all
- `dmesg` shows `Direct firmware load for brcmfmac43602-pcie.bin failed`
- `dmesg` shows `no clm_blob available`

### Recovery Steps:

1. Extract `brcmfmac43602-pcie.bin` from the stock firmware TRX (`RT-AC3200_384.13_10.trx`) or from `linux-firmware`.
2. Copy it to `/lib/firmware/brcm/brcmfmac43602-pcie.bin` on the router.
3. Reboot or reload the driver: `modprobe -r brcmfmac && modprobe brcmfmac`.

If `brcmfmac43602-pcie.txt` is available from your stock NVRAM partition (`mtd1`), copy it to `/lib/firmware/brcm/brcmfmac43602-pcie.txt` to unlock upper 5 GHz channels (52–140, 149+).

## CFE Corruption

CFE lives in `mtd0` (boot partition, 512 KiB). It is **never** touched by OpenWrt sysupgrade. If CFE is corrupted:

1. You will need an external SPI-NAND programmer or a hardware programmer to restore it.
2. There is no software recovery path from a corrupted CFE.
3. Always back up `mtd0` before any flash operation:
   ```sh
   dd if=/dev/mtd0 of=/tmp/mtd0-cfe.bin
   # Copy /tmp/mtd0-cfe.bin off the device
   ```

## USB Recovery

The RT-AC3200 has one USB 3.0 port and two USB 2.0 ports. USB recovery via CFE is not supported — use TFTP recovery mode instead.

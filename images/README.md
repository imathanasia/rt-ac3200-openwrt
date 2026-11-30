# Screenshots and artwork

This folder is what gets pushed to the GitHub repo. Keep the filenames the same so the links in the main `README.md` do not break.

There are two kinds of files here:

- **Fresh screenshots** — the PNGs captured from the live router on 2026-11-30.
- **Hand-crafted artwork that stays** — `logo-rt-ac3200.svg` (the intro picture), `images/badges/*.svg`, the other SVG logos, and the promo graphics (`reddit-*.png`, `ui-*.png`). These were not regenerated or restyled.

## Fresh live capture — 2026-11-30

The screenshots were captured with headless Chromium from the running router. Lab access details and capture plumbing are deliberately not stored in the repo; only the resulting images are.

Most LuCI screenshots use a 1440×900 viewport with 2× device scale (2880×1800 PNGs). `router-page.png` is the crafted standalone page at `/rtac3200.html`, captured at 1274×990 so it matches the visual layout of `reddit-hero.png`. The old LuCI subview at `/cgi-bin/luci/admin/rtac3200` is a different, simpler page; it is not the source for `router-page.png`.

The standalone page source is in `files/www/rtac3200.html`. The current v1.5 image ships the hero SVG, QR images and CGI backend. If an older flashed unit shows `–` dashes, it does not have the v1.5 page backend yet.

### Updated in this capture

| File | Page |
|---|---|
| `luci-login.png` | LuCI login |
| `luci-overview.png` | Status → Overview |
| `luci-statistics.png` | Statistics → Graphs (collectd/RRD) |
| `luci-nlbwmon.png` | Statistics → nlbwmon (per-device traffic) |
| `luci-vnstat2.png` | Statistics → vnstat2 (totals) |
| `luci-wireless.png` | Network → Wireless (3 radios) |
| `luci-sqm.png` | Services → SQM (cake) |
| `luci-tailscale.png` | Services → Tailscale |
| `router-page.png` | crafted standalone `/rtac3200.html` page |
| `adguard-login.png` | AdGuard Home login |
| `adguard.png` | AdGuard Home dashboard |

### Removed before push

These were stale, unreferenced plain screenshots from the old firmware: `luci-aria2.png`, `luci-filemanager.png`, `luci-irqbalance.png`, `luci-realtime.png`. The temporary capture folders `pre-live-2026-11-30/` and `live-2026-11-30/` were also removed. Nothing under `badges/`, no SVG logo, and no crafted promo graphic was removed.

Lab-specific IPs and MACs were redacted from the images before publishing. Standard router defaults such as `192.168.1.1` and the recovery PC address `192.168.1.10` are kept because they are part of the setup instructions. The crafted artwork keeps its layout; only identifying text was replaced.

All README image links were checked and resolve to files in this folder.

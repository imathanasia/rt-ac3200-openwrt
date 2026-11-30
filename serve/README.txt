# RT-AC3200 build artifact

Built from OpenWrt v25.12.6, target bcm53xx/generic, device asus_rt-ac3200.
Flash via ASUS recovery mode. Do not use 30-30-30.

Default LAN: 192.168.1.1/24, DHCP on, WAN DHCP client, root/ac3200-admin.
Default Wi-Fi: ON — AC3200-2G ch1 HT20, AC3200-5G ch36 VHT40, AC3200-5G-2 ch44 VHT40.
Firmware Version: OpenWrt 25.12 · imathanasia · https://github.com/imathanasia
Model: ASUS RT-AC3200 · Mod by imathanasia.
DNS: dnsmasq -> AdGuard Home 127.0.0.1#5353 -> public fallback; NextDNS/https-dns-proxy/smartdns removed.
Project page: crafted standalone /rtac3200.html with live CGI status, hero SVG and Wi-Fi QR images.

Verify:
  sha256sum -c SHA256SUMS

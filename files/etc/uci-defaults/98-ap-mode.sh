#!/bin/sh
set -eu

LAN_IP="192.168.1.1"
LAN_MASK="255.255.255.0"

uci -q set network.lan.proto='static'
uci -q set network.lan.ipaddr="$LAN_IP"
uci -q set network.lan.netmask="$LAN_MASK"
uci -q delete network.lan.gateway
uci -q delete network.lan.dns

uci -q set network.wan.proto='dhcp'
uci -q delete network.wan.ipaddr
uci -q delete network.wan.netmask
uci -q delete network.wan.gateway
uci -q delete network.wan.dns

uci -q set dhcp.lan.ignore='0'
uci -q delete dhcp.lan.dhcp_option
uci -q set dhcp.lan.start='100'
uci -q set dhcp.lan.limit='150'
uci -q set dhcp.lan.leasetime='12h'

uci -q delete dhcp.@dnsmasq[0].server
uci -q add_list dhcp.@dnsmasq[0].server='127.0.0.1#5353'
uci -q add_list dhcp.@dnsmasq[0].server='9.9.9.9'
uci -q set dhcp.@dnsmasq[0].noresolv='1'

uci commit network
uci commit dhcp

logger -t ac3200-image "router mode: LAN $LAN_IP/24, DHCP on, WAN DHCP, DNS via AdGuard"

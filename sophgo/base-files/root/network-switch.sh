#!/bin/sh
# WiFi AP/STA switch for the Milk-V DuoS AIC8800 radio.
#   /root/network-init.sh sta
#   /root/network-init.sh ap
#   /root/network-init.sh sta noreload   (used on first boot before netifd)
#
# Default station network: open 5 GHz MERCURY_AB46 (channel 149, VHT).
WIFI_STA_SSID="${WIFI_STA_SSID:-MERCURY_AB46}"
WIFI_STA_BAND="${WIFI_STA_BAND:-5g}"
WIFI_STA_HTMODE="${WIFI_STA_HTMODE:-VHT80}"
WIFI_AP_SSID="${WIFI_AP_SSID:-OpenWrt}"
WIFI_AP_CHANNEL="${WIFI_AP_CHANNEL:-36}"
WIFI_AP_HTMODE="${WIFI_AP_HTMODE:-HE80}"

wifi_set_mode() {
	local mode="$1"
	local action="${2:-reload}"
	local iface=default_radio0

	if [ ! -f /etc/config/wireless ] && [ -x /sbin/wifi ]; then
		/sbin/wifi config
	fi
	if ! uci -q get wireless.radio0 >/dev/null 2>&1; then
		echo "WiFi radio0 not found; cannot set mode $mode" >&2
		return 1
	fi
	if ! uci -q get "wireless.$iface" >/dev/null 2>&1; then
		uci set "wireless.$iface=wifi-iface"
	fi

	uci set wireless.radio0.disabled=0

	if [ "$mode" = "sta" ]; then
		uci set wireless.radio0.band="$WIFI_STA_BAND"
		uci set wireless.radio0.channel=auto
		uci set wireless.radio0.htmode="$WIFI_STA_HTMODE"
		uci set "wireless.$iface.mode=sta"
		uci set "wireless.$iface.ssid=$WIFI_STA_SSID"
		uci set "wireless.$iface.encryption=none"
		uci -q delete "wireless.$iface.key"
		uci set "wireless.$iface.network=wwan"
		uci set "wireless.$iface.disabled=0"

		uci set network.wwan=interface
		uci set network.wwan.proto=dhcp
		if uci -q get 'firewall.@zone[1]' >/dev/null 2>&1; then
			uci -q del_list 'firewall.@zone[1].network=wwan'
			uci add_list 'firewall.@zone[1].network=wwan'
		fi
	else
		uci set wireless.radio0.band=5g
		uci set wireless.radio0.channel="$WIFI_AP_CHANNEL"
		uci set wireless.radio0.htmode="$WIFI_AP_HTMODE"
		uci set "wireless.$iface.mode=ap"
		uci set "wireless.$iface.ssid=$WIFI_AP_SSID"
		uci set "wireless.$iface.encryption=none"
		uci -q delete "wireless.$iface.key"
		uci set "wireless.$iface.network=lan"
		uci set "wireless.$iface.disabled=0"
	fi

	uci commit wireless
	if [ "$mode" = "sta" ]; then
		uci commit network
		uci commit firewall
	fi

	if [ "$action" != "noreload" ]; then
		/sbin/wifi reload
		[ -x /etc/init.d/firewall ] && /etc/init.d/firewall reload
	fi
	return 0
}

case "${1:-}" in
sta|ap)
	wifi_set_mode "$1" "${2:-reload}"
	exit $?
	;;
esac

##
## network settings
##
# echo "first init bash?(y or n)"
# read answer
# case "$answer" in
# "y"|\
# "Y")
# echo "请输入您自定义的设备静态ip地址(Please enter the static IP address you defined for the duo-board):"
# read ipaddr
# if [ -z "$ipaddr" ]; then
#     echo 'ipaddress is 192.168.1.129'
# elif [ ipaddr != "192.168.1.129" ]; then
#     sed -i 's/192.168.1.129/$(ipaddr)/g' /etc/network-init.sh
# else
#     echo 'ipaddress is 192.168.1.129'
# fi
# echo "请输入您路由器或网关的ip地址(Please enter the IP address of your router or gateway):"
# read gwaddr
# if [ -z "$ipaddr" ]; then
#     echo 'gwaddr is 192.168.1.1'
# elif [gwaddr != "192.168.1.1"]; then
#     sed -i 's/192.168.1.1/$(gwaddr)/g' /etc/network-init.sh
# else
#     echo 'gwaddr is 192.168.1.1'
# fi
# ;;
# *)
#     echo "initial..."
# ;;
# esac
# chmod +x /etc/network-init.sh
# . /etc/network-init.sh

sleep 5
sed -i 's/dl-cdn.alpinelinux.org/mirrors.tuna.tsinghua.edu.cn/g' /etc/apk/repositories
apk add -X https://mirrors.tuna.tsinghua.edu.cn/alpine/latest-stable/main -u alpine-keys  --allow-untrusted

opkg update
apk update
echo 'Installing some necessary packages...'
apk add musl busybox busybox-binsh apk-tools

echo "THE opkg AND apk application-manage-app UPDATE FINISH!"
echo "setup OK!"

##
##  kmod setting # 已弃用
##
# target_dir='/lib/modules/5.10.4-tag-'
# if [ -d target_dir ]; then
#    echo "Welcome to use Duo64m Openwrt."
# else
#    ln -s /lib/modules/5.10.4 /lib/modules/$(uname -r)
#    kmodloader
#    echo "Welcome to use Duo Openwrt."
# fi

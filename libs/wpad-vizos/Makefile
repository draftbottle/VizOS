# SPDX-License-Identifier: GPL-2.0-only
# VizOS wpad (hostapd + wpa_supplicant, mbedTLS, nl80211) for the Sophgo
# vendor 5.10 kernel that has cfg80211 built in. The stock OpenWrt hostapd
# package only enables nl80211 when kmod-cfg80211 (backports) is selected,
# which cannot be built against this vendor kernel; this package forces
# nl80211 support on and installs the netifd wireless scripts itself.
# It also ships the upstream signed regulatory.db/.p7s (the OpenWrt package
# rebuilds regulatory.db from a patched db.txt, which fails the kernel's
# CONFIG_CFG80211_REQUIRE_SIGNED_REGDB check).

include $(TOPDIR)/rules.mk

PKG_NAME:=hostapd
PKG_RELEASE:=1

PKG_SOURCE_PROTO:=git
PKG_SOURCE_URL:=http://w1.fi/hostap.git
PKG_SOURCE_DATE:=2023-06-22
PKG_SOURCE_VERSION:=599d00be9de2846c6ea18c1487d8329522ade22b
PKG_MIRROR_HASH:=828810c558ea181e45ed0c8b940f5c41e55775e2979a15aed8cf0ab17dd7723c

PKG_LICENSE:=BSD-3-Clause
PKG_CPE_ID:=cpe:/a:w1.fi:hostapd
PKG_BUILD_PARALLEL:=1
PKG_ASLR_PIE_REGULAR:=1
PKG_BUILD_FLAGS:=gc-sections lto

include $(INCLUDE_DIR)/package.mk

define Package/wpad-vizos
  SECTION:=net
  CATEGORY:=Network
  SUBMENU:=WirelessAPD
  TITLE:=VizOS wpad (nl80211, mbedTLS) for in-kernel cfg80211
  URL:=http://hostap.epitest.fi/
  DEPENDS:=+libnl-tiny +libubus +libmbedtls +iw +iwinfo
  USERID:=network=101:network=101
  PROVIDES:=wpad wpa-supplicant hostapd hostapd-common
  CONFLICTS:=wpad-basic-mbedtls wpad-basic-wolfssl wpad-basic-openssl wpad-basic wpad-mini wpad-openssl wpad-wolfssl hostapd-basic hostapd-basic-mbedtls hostapd-mbedtls hostapd-mini hostapd-openssl hostapd-wolfssl wpa-supplicant-basic wpa-supplicant-mbedtls wpa-supplicant-mini wpa-supplicant-openssl wpa-supplicant-wolfssl
endef

define Package/wpad-vizos/description
  hostapd and wpa_supplicant with nl80211 and mbedTLS support, designed for
  kernels with built-in cfg80211 (no mac80211 backports).
endef

TARGET_CPPFLAGS := \
	-I$(STAGING_DIR)/usr/include/libnl-tiny \
	-I$(PKG_BUILD_DIR)/src/crypto \
	$(TARGET_CPPFLAGS) \
	-DCONFIG_LIBNL20 \
	-D_GNU_SOURCE

TARGET_LDFLAGS += -lubox -lubus -lm -lnl-tiny -lmbedcrypto -lmbedx509 -lmbedtls

DRIVER_MAKEOPTS := \
	CONFIG_ACS=y \
	CONFIG_DRIVER_NL80211=y \
	CONFIG_IEEE80211AC=y \
	CONFIG_IEEE80211AX=y \
	CONFIG_TLS=mbedtls \
	CONFIG_SAE=y \
	CONFIG_OWE=y

define Build/Configure
	$(CP) ./files/hostapd-basic.config $(PKG_BUILD_DIR)/hostapd/.config
	$(CP) ./files/wpa_supplicant-basic.config $(PKG_BUILD_DIR)/wpa_supplicant/.config
endef

define Build/RunMake
	CFLAGS="$(TARGET_CPPFLAGS) $(TARGET_CFLAGS)" \
	$(MAKE) $(PKG_JOBS) -C $(PKG_BUILD_DIR)/$(1) \
		$(TARGET_CONFIGURE_OPTS) \
		$(DRIVER_MAKEOPTS) \
		LIBS="$(TARGET_LDFLAGS)" \
		LIBS_c="$(TARGET_LDFLAGS_C)" \
		AR="$(TARGET_CROSS)gcc-ar" \
		BCHECK= \
		$(if $(findstring s,$(OPENWRT_VERBOSE)),V=1) \
		$(2)
endef

define Build/Compile
	+$(call Build/RunMake,hostapd,hostapd hostapd_cli)
	+$(call Build/RunMake,wpa_supplicant,wpa_supplicant wpa_cli)
endef

define Package/wpad-vizos/install
	$(INSTALL_DIR) $(1)/usr/sbin $(1)/lib/wifi $(1)/lib/netifd/wireless
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/hostapd/hostapd $(1)/usr/sbin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/hostapd/hostapd_cli $(1)/usr/sbin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/wpa_supplicant/wpa_supplicant $(1)/usr/sbin/
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/wpa_supplicant/wpa_cli $(1)/usr/sbin/
	$(INSTALL_DATA) $(TOPDIR)/package/kernel/mac80211/files/lib/wifi/mac80211.sh $(1)/lib/wifi/
	$(INSTALL_BIN) $(TOPDIR)/package/kernel/mac80211/files/lib/netifd/wireless/mac80211.sh $(1)/lib/netifd/wireless/
	$(INSTALL_DIR) $(1)/etc/init.d $(1)/lib/netifd $(1)/etc/capabilities $(1)/etc/rc.button $(1)/etc/hotplug.d/ieee80211 $(1)/usr/share/acl.d
	$(INSTALL_BIN) $(TOPDIR)/package/network/services/hostapd/files/wpad.init $(1)/etc/init.d/wpad
	$(INSTALL_BIN) $(TOPDIR)/package/network/services/hostapd/files/dhcp-get-server.sh $(1)/lib/netifd/
	$(INSTALL_DATA) $(TOPDIR)/package/network/services/hostapd/files/hostapd.sh $(1)/lib/netifd/
	$(INSTALL_BIN) $(TOPDIR)/package/network/services/hostapd/files/wps-hotplug.sh $(1)/etc/rc.button/wps
	$(INSTALL_DATA) $(TOPDIR)/package/network/services/hostapd/files/wpad_acl.json $(1)/usr/share/acl.d/
	$(INSTALL_DATA) $(TOPDIR)/package/network/services/hostapd/files/wpad.json $(1)/etc/capabilities/
	$(INSTALL_DIR) $(1)/lib/firmware
	$(INSTALL_DATA) ./files/regulatory.db $(1)/lib/firmware/
	$(INSTALL_DATA) ./files/regulatory.db.p7s $(1)/lib/firmware/
endef

$(eval $(call BuildPackage,wpad-vizos))

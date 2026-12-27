# SPDX-License-Identifier: GPL-2.0-only
# Package the AIC8800 SDIO WiFi/Bluetooth modules built from the in-tree
# driver of the Sophgo vendor kernel. The prebuilt modules formerly shipped
# in the board base-files had an incompatible vermagic and must not be used.

include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/kernel.mk

PKG_NAME:=aic8800
PKG_RELEASE:=1

include $(INCLUDE_DIR)/package.mk

define KernelPackage/aic8800
  SUBMENU:=Wireless Drivers
  TITLE:=AIC8800 SDIO WiFi/BT (in-tree Sophgo driver)
  DEPENDS:=@TARGET_sophgo
  FILES:= \
	$(LINUX_DIR)/drivers/net/wireless/aicsemi/aic8800/aic8800_bsp/aic8800_bsp.ko \
	$(LINUX_DIR)/drivers/net/wireless/aicsemi/aic8800/aic8800_fdrv/aic8800_fdrv.ko \
	$(LINUX_DIR)/drivers/net/wireless/aicsemi/aic8800/aic8800_btlpm/aic8800_btlpm.ko
endef

define KernelPackage/aic8800/description
  AIC8800 SDIO WiFi and Bluetooth modules built from the in-tree driver of the
  Sophgo vendor kernel. They are loaded by /etc/init.d/aic8800 after GPIO setup.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
endef

define Build/Configure
endef

define Build/Compile
endef

$(eval $(call KernelPackage,aic8800))

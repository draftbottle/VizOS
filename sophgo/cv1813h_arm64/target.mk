#
# Copyright (C) 2009 OpenWrt.org
#

SUBTARGET:=cv1813h_arm64
BOARDNAME:=cv1813h ARM64 based boards
ARCH:=aarch64
CPU_TYPE:=cortex-a53
DTSDIR:=cvitek

DEVICE_PACKAGES :=


define Target/Description
	Build firmware images for sophgo cv1813h ARM64 based boards.
endef

# SPDX-License-Identifier: GPL-2.0-only
define Device/milk-v-duos-arm64
  DEVICE_VENDOR := milkv.io
  DEVICE_MODEL := milkv-duos
  DEVICE_DTS_DIR := ${PWD}/cv1813h_arm64/dts
  DEVICE_DTS := cv1813h_milkv_duos_sd_arm64
endef
TARGET_DEVICES += milk-v-duos-arm64

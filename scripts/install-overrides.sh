#!/bin/sh
# VizOS overlay package installer.
#
# Run from the OpenWrt build root after "./scripts/feeds update -a":
#   feeds/vizos/scripts/install-overrides.sh
#
# Overlays live in <VizOS>/libs/<package>/ and are installed as
# package/feeds/vizos/<package>, replacing an identically named package from
# another feed. Other feeds are not modified; only the derived symlink in
# package/feeds/ is switched. Patches inside the overlay package are applied
# automatically during its Build/Prepare.
set -e

VIZOS_DIR="${VIZOS_DIR:-feeds/vizos}"

if [ ! -d "$VIZOS_DIR/libs" ]; then
    echo "VizOS overlays: $VIZOS_DIR/libs not found, nothing to do"
    exit 0
fi

for mk in "$VIZOS_DIR"/libs/*/Makefile; do
    [ -f "$mk" ] || continue
    pkg="$(basename "$(dirname "$mk")")"

    echo "VizOS overlay: installing '$pkg' from feed vizos"

    # Remove the same-named package link installed from other feeds.
    # package/feeds is derived state (not a feed source tree), so this only
    # switches which copy the build sees. Do NOT use "feeds uninstall" here:
    # it refreshes .config and would drop symbols that are temporarily missing.
    for link in package/feeds/*/"$pkg"; do
        [ -L "$link" ] || continue
        [ "$link" = "package/feeds/vizos/$pkg" ] && continue
        rm -f "$link"
    done

    # Install the VizOS copy; its patches/ are applied during prepare.
    ./scripts/feeds install -p vizos "$pkg"
done

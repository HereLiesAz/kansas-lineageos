#!/bin/bash
# Add stock hwservicemanager + the HIDL allocator service to Lineage's system_ext and
# repack it as erofs, using the build's own build_image and image properties.
# Why: docs/bringup-log.md, finding 3. Obsolete once device.mk builds hwservicemanager
# itself (docs/known-issues.md, "Proper HIDL build").
#
# Usage: scripts/patch-system-ext-hidl.sh <lineage_tree> <stock_hidl_dir> <out_dir>
#   <stock_hidl_dir> comes from scripts/pull-stock-hidl.sh.
# Result: <out_dir>/system_ext.img. Flash it to system_ext_<slot> in fastbootd; the image
# is bigger than the stock-sized partition, so run
#   fastboot resize-logical-partition system_ext_b <printed size>
# first (docs/install-slot-b.md).
set -euo pipefail
TREE=${1:?lineage tree}; S=${2:?stock hidl dir}; OUT=${3:?out dir}
P=$TREE/out/target/product/kansas
INFO=$P/obj/PACKAGING/system_ext_intermediates/system_ext_image_info.txt
for f in hwservicemanager hwservicemanager.rc android.hidl.allocator@1.0-service \
         android.hidl.allocator@1.0-service.rc android.hidl.allocator@1.0-service.xml; do
  [ -f "$S/$f" ] || { echo "missing $S/$f"; exit 1; }
done
[ -f "$INFO" ] || { echo "missing $INFO: build system_ext first (m systemextimage)"; exit 1; }
W=$(mktemp -d)
cp -a "$P/system_ext" "$W/se"; chmod -R u+w "$W/se"
install -m 755 "$S/hwservicemanager"                   "$W/se/bin/hwservicemanager"
install -m 755 -D "$S/android.hidl.allocator@1.0-service" "$W/se/bin/hw/android.hidl.allocator@1.0-service"
install -m 644 "$S/hwservicemanager.rc"                "$W/se/etc/init/hwservicemanager.rc"
install -m 644 "$S/android.hidl.allocator@1.0-service.rc" "$W/se/etc/init/android.hidl.allocator@1.0-service.rc"
install -m 644 -D "$S/android.hidl.allocator@1.0-service.xml" "$W/se/etc/vintf/manifest/android.hidl.allocator@1.0-service.xml"
mkdir -p "$OUT"
( cd "$TREE" && PATH="$TREE/out/host/linux-x86/bin:$PATH" \
  build_image "$W/se" "$INFO" "$OUT/system_ext.img" "$P" )
chmod -R u+w "$W"; rm -rf "$W"
echo "size: $(stat -c %s "$OUT/system_ext.img")"
sha256sum "$OUT/system_ext.img"
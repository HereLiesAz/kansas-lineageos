#!/usr/bin/env bash
# Pulls the MediaTek IMS stack from a stock-booted Moto G 2025 (kansas) over adb into
# device/motorola/kansas/ims/blobs/. Nothing here carries IMEI or calibration data (code and
# permission XML only). blobs/ is gitignored: the binaries are Motorola/MediaTek's, not this repo's.
set -euo pipefail
DEST="$(cd "$(dirname "$0")/.." && pwd)/device/motorola/kansas/ims/blobs"
ADB=${ADB:-adb}   # under WSL: ADB=adb.exe
$ADB get-state >/dev/null
mkdir -p "$DEST"
pull() { mkdir -p "$DEST/$(dirname "$1")"; local out="$DEST/$1"; [[ $ADB == *.exe ]] && out=$(wslpath -w "$out"); $ADB pull "/system_ext/$1" "$out" >/dev/null; echo "$1"; }
for f in \
  framework/{com.mediatek.ims.rcsua,mediatek-carrier-config-manager,mediatek-common,mediatek-framework,mediatek-ims-base,mediatek-ims-oem-plugin,mtk-moto-ims-ext,mtk-moto-telephony-ext,mtk-telephony-common}.jar \
  lib64/{libimsma,libimsma_adapt,libimsma_rtp,libimsma_socketwrapper}.so \
  etc/permissions/com.mediatek.ims.rcsua.xml etc/sysconfig/com.mediatek.ims.config.xml \
  priv-app/{ApmService,ImsService,MtkCapCtrl,MtkGbaService,MtkTelephonyAssist,RcsUaService}/\*.apk \
  app/{OP12Ims,mediatek-res}/\*.apk; do
  case "$f" in *'*'*) for g in $($ADB shell "ls /system_ext/$f" | tr -d '\r'); do pull "${g#/system_ext/}"; done;; *) pull "$f";; esac
done
echo "Done: $DEST"
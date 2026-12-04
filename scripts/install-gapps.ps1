<#
 Install LiteGapps superlite into slot B from TWRP. GApps are not part of this ROM; this is
 for people who want them. Run it with the phone in TWRP, slot B.
 Usage:  .\install-gapps.ps1 -Zip C:\path\LiteGapps-superlite-arm64-16.0-YYYYMMDD-official.zip
 Use superlite only. Other variants (user, pixel) and other packages (NikGapps core,
 MindTheGapps) need more room than slot B has and either abort or skip Google Play services
 (GmsCore), which leaves a Play Store without Play services. Get the zip from
 https://litegapps.github.io . Writes nothing outside slot B.
 The ROM must have about 270 MB free in /product (see docs/install-slot-b.md); the script
 checks and stops before touching anything if it does not.
#>
param([Parameter(Mandatory)][string]$Zip)
$ErrorActionPreference = 'Stop'

# Payload of LiteGapps-superlite-arm64-16.0-20261204: product 271335068 B (GmsCore, Phonesky,
# two sync adapters) + system_ext ~1.1 MB. Limits below are in KiB, with a little slack.
$needProductKiB   = 270000
$needSystemExtKiB = 2048

function Invoke-Adb { param([string[]]$a) $o = & adb @a 2>&1 | ForEach-Object { $_.ToString() }; $o }

# 1. The zip
if (-not (Test-Path $Zip)) { throw "Zip not found: $Zip" }
$name = Split-Path $Zip -Leaf
if ($name -notlike 'LiteGapps-superlite-arm64-16.0-*-official.zip') {
  throw "Use LiteGapps superlite for arm64, Android 16.0 (LiteGapps-superlite-arm64-16.0-*-official.zip). Got: $name"
}
if ((Get-Item $Zip).Length -gt 150MB) { throw "That zip is too large for superlite: $name" }

# 2. The phone: TWRP, slot B only
if ((Invoke-Adb 'get-state') -ne 'recovery') { throw "Phone is not in TWRP (adb get-state must say 'recovery')." }
if ((Invoke-Adb 'shell','getprop','ro.boot.slot_suffix') -ne '_b') { throw "Slot suffix is not _b. This script only writes slot B." }

# 3. Free space, mounting the slot B partitions read-only
function FreeKiB([string]$part) {
  $mnt = "/mnt/gchk_$part"
  Invoke-Adb 'shell', "mkdir -p $mnt; umount $mnt 2>/dev/null; mount -o ro /dev/block/mapper/${part}_b $mnt" | Out-Null
  $df = Invoke-Adb 'shell', "df -k $mnt" | Select-Object -Last 1
  Invoke-Adb 'shell', "umount $mnt" | Out-Null
  $f = ($df -split '\s+')
  if ($f.Count -lt 5 -or $f[3] -notmatch '^\d+$') { throw "Could not read free space of ${part}_b (is it ext4? erofs is read-only): $df" }
  [int64]$f[3]
}
$prod = FreeKiB 'product'
$sext = FreeKiB 'system_ext'
"Free: product $prod KiB (need $needProductKiB), system_ext $sext KiB (need $needSystemExtKiB)"
if ($prod -lt $needProductKiB -or $sext -lt $needSystemExtKiB) {
  throw "Not enough room in slot B for LiteGapps superlite. Nothing was changed. See docs/install-slot-b.md, 'GApps'."
}

# 4. Sideload. TWRP must be in ADB Sideload mode.
"On the phone: TWRP > Advanced > ADB Sideload > swipe to start. Waiting up to 2 minutes..."
$t = [Diagnostics.Stopwatch]::StartNew()
while ((Invoke-Adb 'get-state') -ne 'sideload') {
  if ($t.Elapsed.TotalSeconds -gt 120) { throw "Phone never entered sideload mode." }
  Start-Sleep 2
}
& adb sideload $Zip
if ($LASTEXITCODE -ne 0) { "adb sideload returned $LASTEXITCODE (TWRP often reports 255 after a finished sideload; checking the result)." }

# 5. Verify what landed
$t = [Diagnostics.Stopwatch]::StartNew()
while ((Invoke-Adb 'get-state') -ne 'recovery') {
  if ($t.Elapsed.TotalSeconds -gt 120) { throw "Phone did not return to recovery. Check TWRP's log." }
  Start-Sleep 2
}
function Has([string]$part, [string]$path) {
  $mnt = "/mnt/gchk_$part"
  Invoke-Adb 'shell', "mkdir -p $mnt; umount $mnt 2>/dev/null; mount -o ro /dev/block/mapper/${part}_b $mnt" | Out-Null
  $r = Invoke-Adb 'shell', "test -e $mnt/$path && echo yes || echo no"
  Invoke-Adb 'shell', "umount $mnt" | Out-Null
  $r -eq 'yes'
}
$gms  = Has 'product'    'priv-app/GmsCore/GmsCore.apk'
$play = Has 'product'    'priv-app/Phonesky/Phonesky.apk'
$gsf  = Has 'system_ext' 'priv-app/GoogleServicesFramework/GoogleServicesFramework.apk'
"GmsCore: $gms   Phonesky: $play   GoogleServicesFramework: $gsf"
if (-not ($gms -and $play -and $gsf)) {
  throw "Incomplete install. Do NOT boot: Play Store without Play services may hang the boot. Re-flash the slot B system set (docs/install-slot-b.md) to clear it."
}
"Installed. Reboot to system from TWRP."
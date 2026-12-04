<#
 Flash the Lineage build into slot B only, with slot B's stock-equivalent set copied
 from the phone's live slot A (a-dump\). Never writes any "_a" partition, nvdata,
 persist, userdata (unless -Wipe) or the preloader.
 Usage:  .\flash_b.ps1            flash slot B, leave slot A active (safe fallback)
         .\flash_b.ps1 -Activate  also make B the active slot and reboot
         .\flash_b.ps1 -Wipe      also run fastboot -w (ERASES userdata, shared by A and B)
#>
param([switch]$Activate, [switch]$Wipe, [string]$From='')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

# 1. Verify every file against SHA256SUMS.txt
foreach ($line in Get-Content "$root\SHA256SUMS.txt") {
  $hash, $rel = $line -split '  ', 2
  $actual = (Get-FileHash (Join-Path $root $rel) -Algorithm SHA256).Hash.ToLower()
  if ($actual -ne $hash) { throw "Hash mismatch: $rel" }
}
"Hashes OK."

function Fb {
  param([string[]]$a)
  if ($a[0] -eq 'flash') {
    if ($a[1] -notmatch '_b$') { throw "Refusing to flash non-B partition: $($a[1])" }
  }
  "fastboot $($a -join ' ')"
  $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
  & fastboot @a 2>&1 | ForEach-Object { $_.ToString() }
  $rc = $LASTEXITCODE; $ErrorActionPreference = $prev
  if ($rc -ne 0) { throw "fastboot failed ($rc): $($a -join ' ')" }
}

# 2. Bootloader mode: physical B partitions, copied from slot A
if ((fastboot devices) -eq $null) { adb reboot bootloader; Start-Sleep 12 }
$physical = 'boot','init_boot','vendor_boot','dtbo','vbmeta','vbmeta_system','md1img','lk','tee','tzapp',
            'scp','sspm','mcupm','spmfw','gz','dpm','pi_img','mcf_ota','vcp',
            'connsys_bt','connsys_gnss','connsys_wifi','logo'
foreach ($p in $physical) { Fb 'flash', "${p}_b", "$root\a-dump\${p}_a.img" }

# 3. fastbootd: logical B partitions (vendor set from slot A, system set from Lineage)
Fb 'reboot', 'fastboot'
Start-Sleep 15
try { Fb 'snapshot-update', 'cancel' } catch { 'snapshot-update cancel: nothing pending' }
foreach ($p in 'vendor','vendor_dlkm','system_dlkm') { Fb 'flash', "${p}_b", "$root\a-dump\${p}_a.img" }
foreach ($p in 'system','system_ext','product')      { Fb 'flash', "${p}_b", "$root\lineage\$p.img" }

if ($Wipe)     { Fb '-w' }
if ($Activate) { Fb '--set-active=b'; Fb 'reboot' }
else { "Done. Slot A is still active. To boot B:  fastboot --set-active=b ; fastboot reboot" }
"Back to A at any time from fastboot:  fastboot --set-active=a"

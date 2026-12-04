<#
 General install: flash the Lineage build into the ACTIVE slot, keeping the phone's own
 vendor, vendor_dlkm, system_dlkm, kernel and firmware exactly as they are. Slot B is
 not needed. Writes only: system, system_ext, product, init_boot, vbmeta (active slot).
 Never writes lk, tee, md1img, preloader, nvdata, nvcfg, nvram, persist, proinfo, protect*,
 or any partition of the other slot. Wipes userdata only with -Wipe.
 Run from the folder that holds: SHA256SUMS.txt, system.img, system_ext.img, product.img,
 init_boot.img.
 Usage:  .\flash-general.ps1 -Vbmeta C:\path\vbmeta_<slot>.img [-Wipe]
   -Vbmeta  YOUR OWN stock vbmeta for the active slot (dump it first; never from this repo).
   -Wipe    fastboot -w (ERASES userdata). Needed on first install.
 Phone must be in fastbootd or bootloader.
#>
param([Parameter(Mandatory)][string]$Vbmeta, [switch]$Wipe)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

foreach ($line in Get-Content "$root\SHA256SUMS.txt") {
  $hash, $rel = $line -split '  ', 2
  if ((Get-FileHash (Join-Path $root $rel) -Algorithm SHA256).Hash.ToLower() -ne $hash) { throw "Hash mismatch: $rel" }
}
"Hashes OK."

$never = '^(lk|preloader|tee|tzapp|md1img|scp|sspm|mcupm|spmfw|gz|dpm|vcp|pi_img|mcf_ota|connsys.*|nvram|nvdata|nvcfg|persist|proinfo|protect\d|prodpersist|frp|boot|vendor_boot|dtbo|vendor|vendor_dlkm|system_dlkm)(_[ab])?$'
$verbs = 'flash', 'delete-logical-partition', 'create-logical-partition', 'resize-logical-partition', 'erase'
function Fb {
  param([string[]]$a)
  for ($i = 0; $i -lt $a.Count - 1; $i++) {
    if ($a[$i] -in $verbs) {
      $name = $a[$i + 1]
      $other = ($name -notmatch "_${slot}`$") -and ($name -notmatch '^(userdata|metadata)$')
      if (($name -match $never) -or $other) { throw "Refusing: $($a -join ' ')" }
    }
  }
  "fastboot $($a -join ' ')"
  $prev = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
  $out = & fastboot @a 2>&1 | ForEach-Object { $_.ToString() }
  $rc = $LASTEXITCODE; $ErrorActionPreference = $prev
  $out
  if ($rc -ne 0) { throw "fastboot failed ($rc): $($a -join ' ')" }
}

# Raw (unsparsed) size: Android sparse header holds block size at 12 and block count at 16.
function RawSize([string]$p) {
  $b = New-Object byte[] 28
  $f = [IO.File]::OpenRead($p); [void]$f.Read($b, 0, 28); $f.Close()
  if ([BitConverter]::ToUInt32($b, 0) -eq 0xED26FF3A) {
    return [uint64][BitConverter]::ToUInt32($b, 12) * [BitConverter]::ToUInt32($b, 16)
  }
  return (Get-Item $p).Length
}

$cur = (& fastboot getvar current-slot 2>&1 | Out-String)
if ($cur -notmatch 'current-slot:\s*([ab])') { throw "Cannot read current-slot. Is the phone in fastboot?" }
$slot = $Matches[1]
"Installing into slot $slot (active). The other slot is not touched."
if ((& fastboot getvar is-userspace 2>&1 | Out-String) -notmatch 'is-userspace:\s*yes') { Fb 'reboot', 'fastboot'; Start-Sleep 15 }
try { Fb 'snapshot-update', 'cancel' } catch { 'snapshot-update cancel: nothing pending' }

# Delete the two small partitions, let flashing system grow, then recreate at exact size.
$se = RawSize "$root\system_ext.img"; $pr = RawSize "$root\product.img"
"Sizes: system_ext $se, product $pr"
foreach ($p in "system_ext_$slot", "product_$slot") { try { Fb 'delete-logical-partition', $p } catch { "$p absent" } }
Fb 'flash', "system_$slot", "$root\system.img"
Fb 'create-logical-partition', "system_ext_$slot", "$se"
Fb 'flash', "system_ext_$slot", "$root\system_ext.img"
Fb 'create-logical-partition', "product_$slot", "$pr"
Fb 'flash', "product_$slot", "$root\product.img"

# Physical: init_boot and a verity-disabled copy of YOUR stock vbmeta.
Fb 'flash', "init_boot_$slot", "$root\init_boot.img"
Fb '--disable-verity', 'flash', "vbmeta_$slot", $Vbmeta
"Read the vbmeta flags back before booting: they must be non-zero."

if ($Wipe) { Fb '-w' }
"Done. fastboot reboot"

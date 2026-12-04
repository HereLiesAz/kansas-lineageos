$root = 'D:\kansas-personal-b\a-dump'
$items = @(
 'boot_a','connsys_bt_a','connsys_gnss_a','connsys_wifi_a','dpm_a','dtbo_a','gz_a','init_boot_a','lk_a','logo_a','mcf_ota_a','mcupm_a','md1img_a','pi_img_a','scp_a','spmfw_a','sspm_a','tee_a','tzapp_a','vbmeta_a','vbmeta_system_a','vcp_a','vendor_boot_a'
) | ForEach-Object { @{ n = $_; p = "/dev/block/by-name/$_" } }
$items += @{ n='vendor_a'; p='/dev/block/mapper/vendor_a' }, @{ n='vendor_dlkm_a'; p='/dev/block/mapper/vendor_dlkm_a' }, @{ n='system_dlkm_a'; p='/dev/block/mapper/system_dlkm_a' }
"START $(Get-Date -f T)" | Out-File "$root\dump.log"
foreach ($i in $items) {
  $out = "$root\$($i.n).img"
  cmd /c "adb exec-out su -c ""dd if=$($i.p) bs=1048576 2>/dev/null"" > ""$out"""
  "{0} {1}" -f $i.n, (Get-Item $out).Length | Out-File "$root\dump.log" -Append
}
"DONE $(Get-Date -f T)" | Out-File "$root\dump.log" -Append
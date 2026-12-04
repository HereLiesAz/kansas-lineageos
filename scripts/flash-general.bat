@echo off
setlocal EnableDelayedExpansion
rem General install, BOTH slots. Lineage goes into slot A and slot B. Slot A keeps your own
rem vendor, vendor_dlkm, system_dlkm, kernel and firmware; slot B gets a copy from your dump
rem of slot A. Slot A's stock system, system_ext and product are ERASED.
rem
rem Run from the folder holding SHA256SUMS.txt, system.img, system_ext.img, product.img,
rem init_boot.img. Needs YOUR OWN dump of slot A (dump-slot-a.bat). fastboot on PATH.
rem
rem   flash-general.bat <dump folder> [--wipe] [--yes]
rem
rem   --wipe  fastboot -w. ERASES userdata (shared by both slots). Needed on first install.
rem   --yes   skip the confirmation prompt.
rem
rem Writes only: system, system_ext, product, init_boot, vbmeta (both slots) and, on slot B
rem only, vendor, vendor_dlkm, system_dlkm and the firmware set copied from the dump.
cd /d "%~dp0"
set "DUMP=%~1"
set "WIPE=0" & set "YES=0"
for %%A in (%2 %3) do (
  if /i "%%A"=="--wipe" set "WIPE=1"
  if /i "%%A"=="--yes" set "YES=1"
)
if "%DUMP%"=="" (echo usage: %~nx0 ^<dump folder^> [--wipe] [--yes] & exit /b 2)
if not exist "%DUMP%\" (echo ERROR: dump folder not found & exit /b 2)

set "PHYS=boot vendor_boot dtbo vbmeta_system md1img lk tee tzapp scp sspm mcupm spmfw gz dpm pi_img mcf_ota vcp connsys_bt connsys_gnss connsys_wifi logo"
set "VEND=vendor vendor_dlkm system_dlkm"
for %%N in (%PHYS% %VEND% vbmeta) do if not exist "%DUMP%\%%N_a.img" (echo ERROR: missing %DUMP%\%%N_a.img & exit /b 2)

for /f "usebackq tokens=1,* delims= " %%A in ("SHA256SUMS.txt") do (
  set "WANT=%%A"
  set "FILE=%%B"
  set "FILE=!FILE:* =!"
  set "GOT="
  for /f "skip=1 delims=" %%H in ('certutil -hashfile "!FILE!" SHA256') do if not defined GOT set "GOT=%%H"
  set "GOT=!GOT: =!"
  if /i not "!GOT!"=="!WANT!" (echo ERROR: hash mismatch: !FILE! & exit /b 1)
)
echo Hashes OK.

if "%YES%"=="0" (
  echo This ERASES slot A's stock Android ^(system, system_ext, product^) and overwrites slot B.
  set /p ANS=Type YES to continue: 
  if not "!ANS!"=="YES" exit /b 1
)

rem Phase 1, bootloader: slot B firmware copy, init_boot and vbmeta for both slots.
call fastboot getvar is-userspace 2>&1 | findstr /c:"is-userspace: yes" >nul
if not errorlevel 1 (call fastboot reboot bootloader & timeout /t 8 /nobreak >nul)
call :waitfb || exit /b 1
for %%P in (%PHYS%) do call fastboot flash %%P_b "%DUMP%\%%P_a.img" || exit /b 1
for %%S in (a b) do (
  call fastboot flash init_boot_%%S init_boot.img || exit /b 1
  call fastboot --disable-verity flash vbmeta_%%S "%DUMP%\vbmeta_a.img" || exit /b 1
)

rem Phase 2, fastbootd: logical partitions.
call fastboot reboot fastboot || exit /b 1
timeout /t 8 /nobreak >nul
call :waitfb || exit /b 1
call fastboot snapshot-update cancel
for %%S in (a b) do for %%P in (system system_ext product) do call fastboot delete-logical-partition %%P_%%S
for %%P in (%VEND%) do call fastboot delete-logical-partition %%P_b
for %%P in (system system_ext product) do (
  for /f %%Z in ('powershell -NoProfile -Command "$b=[IO.File]::OpenRead('%%P.img');$h=New-Object byte[] 28;[void]$b.Read($h,0,28);$b.Close();if([BitConverter]::ToUInt32($h,0)-eq 3978755898){[uint64][BitConverter]::ToUInt32($h,12)*[BitConverter]::ToUInt32($h,16)}else{(Get-Item '%%P.img').Length}"') do set "SZ=%%Z"
  for %%S in (a b) do (
    call fastboot create-logical-partition %%P_%%S !SZ! || exit /b 1
    call fastboot flash %%P_%%S %%P.img || exit /b 1
  )
)
for %%P in (%VEND%) do (
  for %%F in ("%DUMP%\%%P_a.img") do set "SZ=%%~zF"
  call fastboot create-logical-partition %%P_b !SZ! || exit /b 1
  call fastboot flash %%P_b "%DUMP%\%%P_a.img" || exit /b 1
)

if "%WIPE%"=="1" call fastboot -w || exit /b 1
echo Read the vbmeta flags back before booting: they must be non-zero.
echo Done. fastboot reboot
exit /b 0

:waitfb
for /l %%I in (1,1,30) do (
  fastboot getvar product 2>&1 | findstr /c:"product:" >nul && exit /b 0
  timeout /t 2 /nobreak >nul
)
echo ERROR: phone not found
exit /b 1
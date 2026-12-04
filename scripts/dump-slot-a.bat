@echo off
setlocal EnableDelayedExpansion
rem Dump YOUR OWN slot A from the phone over adb. Needed by flash-general: slot B has no
rem working firmware of its own, so it gets a copy of slot A's. Phone in TWRP (adb root) or
rem running Android with root (su). Never use a dump taken from another phone.
rem
rem   dump-slot-a.bat <output folder>
rem
rem Reads only. Keep the folder (also your backup of slot A's firmware). Never commit it.
set "OUT=%~1"
if "%OUT%"=="" (echo usage: %~nx0 ^<output folder^> & exit /b 2)
if not exist "%OUT%" mkdir "%OUT%"

set "SU=su -c"
adb shell id 2>nul | findstr /c:"uid=0" >nul && set "SU="
adb shell "%SU% true" >nul 2>&1
if errorlevel 1 (echo ERROR: no root shell: boot TWRP, or grant root & exit /b 1)

for %%P in (boot init_boot vendor_boot dtbo vbmeta vbmeta_system md1img lk tee tzapp scp sspm mcupm spmfw gz dpm pi_img mcf_ota vcp connsys_bt connsys_gnss connsys_wifi logo) do (
  call :dump %%P /dev/block/by-name/%%P_a || exit /b 1
)
for %%P in (vendor vendor_dlkm system_dlkm) do (
  set "DEV=/dev/block/mapper/%%P_a"
  adb shell "%SU% test -e !DEV!" >nul 2>&1
  if errorlevel 1 set "DEV=/dev/block/by-name/%%P_a"
  call :dump %%P !DEV! || exit /b 1
)
echo Done: %OUT%
exit /b 0

:dump
cmd /c "adb exec-out ""%SU% dd if=%2 bs=1048576 2>/dev/null"" > ""%OUT%\%1_a.img"""
set "WANT="
for /f %%W in ('adb shell "%SU% blockdev --getsize64 %2"') do set "WANT=%%W"
for %%F in ("%OUT%\%1_a.img") do set "GOT=%%~zF"
if not "!GOT!"=="!WANT!" (echo ERROR: %1_a: got !GOT! bytes, partition is !WANT! & exit /b 1)
echo %1_a !GOT!
exit /b 0
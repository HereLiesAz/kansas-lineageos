@echo off
setlocal EnableDelayedExpansion
rem One command: dump your slot A, free the fingerprint store, flash both slots, set slot A
rem active, reboot. Runs dump-slot-a.bat and flash-general.bat; keep them and
rem fix-tzapp.device.sh in this folder.
rem
rem Start with the phone booted into TWRP (must already be installed) or Android with root.
rem ERASES userdata and slot A's stock system, system_ext and product. Back up first.
rem
rem   flash-all.bat [dump folder] [--yes]
rem
rem   dump folder  where your slot A dump goes (default slot-a-dump). Reused if complete.
rem   --yes        skip the confirmation prompt.
cd /d "%~dp0"
set "DUMP=slot-a-dump" & set "YES="
for %%A in (%1 %2) do (
  if /i "%%~A"=="--yes" (set "YES=--yes") else if not "%%~A"=="" set "DUMP=%%~A"
)
where adb >nul 2>&1 || (echo ERROR: adb not on PATH & exit /b 2)
where fastboot >nul 2>&1 || (echo ERROR: fastboot not on PATH & exit /b 2)

echo == 1/4 Checking the phone
set "STATE="
for /f "delims=" %%S in ('adb get-state 2^>nul') do set "STATE=%%S"
if /i "!STATE!"=="device" goto :havephone
if /i "!STATE!"=="recovery" goto :havephone
echo ERROR: no adb device. Boot TWRP first ^(it must already be installed^) and connect USB. & exit /b 1
:havephone
set "DEV="
for /f "delims=" %%D in ('adb shell getprop ro.product.device') do set "DEV=%%D"
set "DEV=!DEV: =!"
if /i not "!DEV!"=="kansas" (echo ERROR: this phone is not kansas ^(Moto G 2025^). Stopping. & exit /b 1)

echo == 2/4 Dumping slot A to %DUMP%
if exist "%DUMP%\system_dlkm_a.img" (
  echo Dump already complete, reusing it.
) else (
  call dump-slot-a.bat "%DUMP%" || exit /b 1
)

echo == 3/4 Fingerprint fix ^(frees space on tzapp so all fingerprints enrol^)
adb push fix-tzapp.device.sh /tmp/fix-tzapp.device.sh >nul
set "FIXOK="
for /f "delims=" %%L in ('adb shell sh /tmp/fix-tzapp.device.sh') do (
  echo %%L
  echo %%L | findstr /b /c:"FIXTZ:DONE" /c:"FIXTZ:ALREADY" >nul && set "FIXOK=1"
)
if not defined FIXOK echo WARNING: fingerprint fix not applied ^(see above^). Flashing continues; enrolment may fail at the last scan.

echo == 4/4 Flashing both slots
adb reboot bootloader
for /l %%I in (1,1,30) do (
  fastboot getvar product 2>&1 | findstr /c:"product:" >nul && goto :inboot
  timeout /t 2 /nobreak >nul
)
echo ERROR: phone did not reach the bootloader & exit /b 1
:inboot
call flash-general.bat "%DUMP%" --wipe %YES% || exit /b 1
call fastboot set_active a || exit /b 1
call fastboot reboot
echo Done. First boot takes 3 to 5 minutes. Then enrol your fingerprints.
echo Keep %DUMP%: it is your slot A firmware backup.
exit /b 0
@echo off
rem Full install for Moto G 2025 (kansas, XT2513-1), both slots. Ends in TWRP so you can flash GApps.
rem   flash.bat --firmware <official firmware zip or folder> [--tools <WSL path to LineageOS host bin>] [--work <dir>] [--yes]
rem Run from the unzipped release folder. Needs adb, fastboot, and WSL with unzip simg2img lpunpack lpmake
rem sha256sum (they build super.img; see build-super.sh). Phone: USB debugging on, or in the bootloader.
setlocal EnableDelayedExpansion
set "HERE=%~dp0"
set "FW=" & set "TOOLS=" & set "WORK=%HERE%fw-work" & set "YES=0"
:args
if "%~1"=="" goto argsdone
if /i "%~1"=="--firmware" (set "FW=%~2" & shift & shift & goto args)
if /i "%~1"=="--tools" (set "TOOLS=%~2" & shift & shift & goto args)
if /i "%~1"=="--work" (set "WORK=%~2" & shift & shift & goto args)
if /i "%~1"=="--yes" (set "YES=1" & shift & goto args)
echo unknown arg %~1 & exit /b 2
:argsdone
if "%FW%"=="" (echo usage: flash.bat --firmware ^<zip or folder^> [--tools ^<dir^>] [--work ^<dir^>] [--yes] & exit /b 2)
for %%t in (adb fastboot wsl) do where %%t >nul 2>nul || (echo missing tool: %%t & exit /b 1)
set "TW=%HERE%twrp_vendor_boot.img"
if not exist "%TW%" set "TW=%HERE%..\..\device\motorola\kansas\prebuilts\twrp_vendor_boot.img"
if not exist "%TW%" (echo twrp_vendor_boot.img not found next to this script & exit /b 1)
set "PHYS=tee mcupm pi_img sspm dtbo logo spmfw scp vbmeta_system dpm gz mcf_ota vcp connsys_bt connsys_gnss connsys_wifi boot"

echo ERASES all user data, FRP and the Google account lock. Flashes both slots.
echo Keeps lk, modem (md1img), IMEI/calibration/persist and bootloader-unlock state.
echo Boot slot A afterwards.
if "%YES%"=="0" (choice /c yn /m "Continue" & if errorlevel 2 exit /b 1)

if not exist "%WORK%" mkdir "%WORK%"
set "BS=%HERE%build-super.sh"
for /f "usebackq delims=" %%i in (`wsl wslpath -a "%HERE:~0,-1%"`) do set "HEREW=%%i/"
for /f "usebackq delims=" %%i in (`wsl wslpath -a "%WORK%"`) do set "WORKW=%%i/"
for /f "usebackq delims=" %%i in (`wsl wslpath -a "%FW%"`) do set "FWW=%%i"
set "TOOLSARG="
if not "%TOOLS%"=="" set "TOOLSARG=--tools '%TOOLS%'"
wsl bash -c "'%HEREW%build-super.sh' --firmware '%FWW%' --release '%HEREW%' --work '%WORKW%' %TOOLSARG%" || (echo super build failed & exit /b 1)
if exist "%FW%\flashfile.xml" (set "FWD=%FW%") else (set "FWD=%WORK%\fw")

adb get-state >nul 2>nul && (adb reboot bootloader & timeout /t 8 >nul)
fastboot getvar product 2>&1 | findstr /i product >nul || (echo no fastboot device & exit /b 1)
for %%s in (a b) do (
  for %%p in (%PHYS%) do if exist "!FWD!\%%p.img" call :F flash %%p_%%s "!FWD!\%%p.img" || exit /b 1
  call :F flash vendor_boot_%%s "%TW%" || exit /b 1
  call :F flash init_boot_%%s "%HERE%init_boot.img" || exit /b 1
  call :F --disable-verity --disable-verification flash vbmeta_%%s "!FWD!\vbmeta.img" || exit /b 1
)
call :F flash super "%WORK%\super.img" || exit /b 1
for %%p in (userdata metadata debug_token frp) do fastboot erase %%p
call :F set_active a || exit /b 1
call :F reboot recovery || exit /b 1

adb wait-for-recovery
adb push "%HERE%twrp-phase.device.sh" /tmp/twrp-phase.sh
adb shell sh /tmp/twrp-phase.sh > "%WORK%\twrp-phase.log"
type "%WORK%\twrp-phase.log"
findstr /c:"TWRP-PHASE-OK" "%WORK%\twrp-phase.log" >nul || (echo TWRP phase failed & exit /b 1)
adb reboot recovery
adb wait-for-recovery
echo DONE. Phone is in TWRP (slot A). Flash GApps now if you want them, then Reboot ^> System.
exit /b 0

:F
echo fastboot %*
fastboot %*
if errorlevel 1 (echo FAILED: fastboot %* & exit /b 1)
exit /b 0
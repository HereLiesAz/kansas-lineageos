@echo off
rem Frees space in tzapp so fingerprints can be enrolled. See fix-fingerprint.sh for the why.
rem Run on the booted phone, USB debugging on. Needs adb root (userdebug build).
adb root >nul
timeout /t 3 /nobreak >nul
adb push "%~dp0fix-tzapp.device.sh" /data/local/tmp/ >nul
adb shell sh /data/local/tmp/fix-tzapp.device.sh
echo Now delete failed fingerprints in Settings and enrol again.

# Bluetooth audio on kansas

Symptom: a Bluetooth device connects but no audio reaches it.

Cause: the stock (Android 13) vendor `audio.bluetooth.default` reads MediaTek's
audio session libraries, while the Bluetooth stack registers its session in the
standard one. The module replaces it with AOSP's implementation, adapted to the
Android 13 vendor libraries:

- `vendor_shim.cc`: functions the old session and C++ libraries lack.
- `BluetoothAudioSession.h`: a fifth callback the old library copies.
- `device_port_proxy.cc`: reads only the PCM part of the old `AudioConfiguration`.

The ROM does not ship the vendor partition, so this is a Magisk module, not part
of the images.

Build (tree already built once for `lineage_kansas`):

    bluetooth-audio/build.py ~/android/evox bt-audio.zip

Install in Magisk (Modules, Install from storage) and reboot.

Verified 12/13/2026 on one phone, Evolution X: media playback over A2DP.
Unverified: calls, microphone, hearing aids, other ROM builds. The clang version
in `build.py` is pinned to that tree.

## In the ROM

The device tree installs the fixed HAL in `system_ext/etc/kansas-bt/`, and
`init/kansas-bt-audio.rc` mounts it over the vendor copy at boot, so Magisk is not
needed. `link-single.py` rebuilds that library. Tested by patching a released
`system_ext.img`, media playback only; a full ROM build with these files has not
been run.

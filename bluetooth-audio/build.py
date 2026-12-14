#!/usr/bin/env python3
"""Build the kansas Bluetooth audio Magisk module.

Usage: bluetooth-audio/build.py <android_tree> <out.zip>

The tree must have been built at least once for lineage_kansas (soong's ninja
graph and `m audio.bluetooth.default` outputs). The script reuses that graph's
compile and link commands, so it never re-runs soong analysis. It applies the two
patches, compiles, and takes them out again, leaving the tree as it found it.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile

VERSION = 6
HERE = os.path.dirname(os.path.abspath(__file__))
BT = 'packages/modules/Bluetooth'
SRC = BT + '/system/audio_bluetooth_hw/'
PATCHES = [('hardware/interfaces', 'hardware_interfaces.patch'), (BT, 'packages_modules_Bluetooth.patch')]
NDK_LIBS = ['android.hardware.bluetooth.audio-V5-ndk.so',
            'android.hardware.audio.common-V4-ndk.so',
            'android.media.audio.common.types-V4-ndk.so']


def sh(cmd):
    r = subprocess.run(['bash', '-c', cmd], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f'FAILED: {cmd[:200]}\n{r.stdout[-2000:]}\n{r.stderr[-4000:]}')
    return r.stdout


def compile_like(command, source, obj):
    """Reuse a ninja compile command for another source or output file."""
    toks, out, i = command.split(), [], 0
    while i < len(toks):
        t = toks[i]
        if t.endswith(('clang-wrapper', 'ccache')):
            i += 1
        elif t in ('-MF', '-MT', '-MQ'):
            i += 2
        elif t in ('-MD', '-MMD'):
            i += 1
        elif t == '-o':
            out += ['-o', obj]
            i += 2
        elif t.endswith('audio_bluetooth_hw/stream_apis.cc') or t.endswith('audio_bluetooth_hw/device_port_proxy.cc'):
            out.append(source)
            i += 1
        else:
            out.append(t)
            i += 1
    sh(' '.join(out))


def main():
    tree, zip_path = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    os.chdir(tree)
    work = tempfile.mkdtemp(prefix='btaudio-')
    lib64 = 'out/target/product/kansas/vendor/lib64/'
    ninja = 'prebuilts/build-tools/linux-x86/bin/ninja -f out/combined-lineage_kansas.ninja'
    base = ('out/soong/.intermediates/' + SRC + 'audio.bluetooth.default/'
            'android_vendor_arm64_armv8-2a-dotprod_cortex-a76_shared_cfi/')
    target = base + 'unstripped/audio.bluetooth.default.so'
    commands = sh(f'{ninja} -t commands {target}').splitlines()

    def compile_command(name):
        found = [c for c in commands if ' -c ' in c and f'audio_bluetooth_hw/{name}' in c]
        assert len(found) == 1, (name, len(found))
        return found[0]

    link = [c for c in commands if f' -o {target}' in c]
    assert len(link) == 1
    link = link[0]

    # A source file an earlier manual build left behind would block the patch.
    applied = []
    try:
        for repo, patch in PATCHES:
            sh(f'git -C {repo} apply {HERE}/patches/{patch}')
            applied.append((repo, patch))
        proxy_obj = work + '/device_port_proxy.o'
        shim_obj = work + '/vendor_shim.o'
        compile_like(compile_command('device_port_proxy.cc'), SRC + 'device_port_proxy.cc', proxy_obj)
        compile_like(compile_command('stream_apis.cc'), SRC + 'vendor_shim.cc', shim_obj)
    finally:
        for repo, patch in reversed(applied):
            sh(f'git -C {repo} apply -R {HERE}/patches/{patch}')

    rsp = next(t for t in link.split() if t.startswith('@'))
    objects = open(rsp[1:]).read().split()
    objects = [o for o in objects if not o.endswith('vendor_shim.o')]
    hits = [n for n, o in enumerate(objects) if o.endswith('/device_port_proxy.o')]
    assert len(hits) == 1, hits
    objects[hits[0]] = proxy_obj
    with open(work + '/link.rsp', 'w') as f:
        f.write(' '.join(objects + [shim_obj]) + '\n')
    unstripped = work + '/unstripped.so'
    sh(link.replace(rsp, '@' + work + '/link.rsp').replace(f' -o {target}', f' -o {unstripped}'))
    final = work + '/audio.bluetooth.default.so'
    sh(f'prebuilts/clang/host/linux-x86/clang-r563880c/bin/llvm-strip --strip-all -o {final} {unstripped}')

    with zipfile.ZipFile(zip_path, 'w', zipfile.ZIP_DEFLATED) as z:
        z.writestr('module.prop', open(HERE + '/module.prop').read().replace('@VERSION@', str(VERSION)))
        z.write(HERE + '/customize.sh', 'customize.sh')
        z.write(final, 'system/vendor/lib64/hw/audio.bluetooth.default.so')
        for name in NDK_LIBS:
            z.write(lib64 + name, 'system/vendor/lib64/' + name)
    shutil.rmtree(work)
    print('wrote', zip_path)


main()

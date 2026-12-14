#!/usr/bin/env python3
"""Build the single-file audio.bluetooth.default.so the ROM ships.

Usage: bluetooth-audio/link-single.py <android_tree> <out.so>

build.py with the three AIDL ndk libraries linked into the HAL, so that one file
can be mounted over the vendor copy. Same requirements as build.py.
"""
import os
import subprocess
import sys
import tempfile
import zipfile

here = os.path.dirname(os.path.abspath(__file__))
tree, out = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
src = open(os.path.join(here, 'build.py')).read()

a = "    with open(work + '/link.rsp', 'w') as f:\n        f.write(' '.join(objects + [shim_obj]) + '\\n')\n"
assert a in src
b = '''    extra = []
    for name in ('android.hardware.bluetooth.audio-V5-ndk', 'android.hardware.audio.common-V4-ndk',
                 'android.media.audio.common.types-V4-ndk'):
        used = [o for o in objects if o.endswith('/' + name + '.so')]
        pats = [os.path.dirname(used[0])] if used else glob.glob(
            f'out/soong/.intermediates/**/{name}/android_vendor*arm64*cortex-a76_shared*', recursive=True)
        dirs = []
        for d in pats:
            while '_shared' not in os.path.basename(d):
                d = os.path.dirname(d)
            dirs.append(d)
        objs = [o for o in open(dirs[0] + '/unstripped/' + name + '.so.rsp').read().split() if o.endswith('.o')]
        objs = [o for o in objs if '/bionic/' not in o]
        missing = [o for o in objs if not os.path.exists(o)]
        assert not missing, missing[:2]
        assert objs, (name, dirs)
        print(name, len(objs), 'objects', len(dirs), 'variants', dirs[0].split('/')[-1])
        extra += objs
        extra += [t for t in open(dirs[0] + '/unstripped/' + name + '.so.rsp').read().split() if t.endswith('.so') and '/android.hardware.common' in t and t not in objects and t not in extra and 'audio.common' not in os.path.basename(t)]
        objects = [o for o in objects if name not in os.path.basename(o)]
    with open(work + '/link.rsp', 'w') as f:
        f.write(' '.join(objects + [shim_obj] + extra) + '\\n')
'''
src = src.replace(a, b).replace('import os\n', 'import os\nimport glob\n')
start = src.index('NDK_LIBS = [')
src = src[:start] + 'NDK_LIBS = []' + src[src.index(']', start) + 1:]
src = src.replace('HERE = os.path.dirname(os.path.abspath(__file__))', f'HERE = {here!r}')
with tempfile.TemporaryDirectory() as work:
    script, module = os.path.join(work, 'build.py'), os.path.join(work, 'module.zip')
    with open(script, 'w') as f:
        f.write(src)
    subprocess.run([sys.executable, script, tree, module], check=True)
    with open(out, 'wb') as f:
        f.write(zipfile.ZipFile(module).read('system/vendor/lib64/hw/audio.bluetooth.default.so'))

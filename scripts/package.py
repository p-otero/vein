"""Post-process a Blood-built Windows executable for Vein:
sets the GUI subsystem (no console window), embeds the application icon,
and writes VS_VERSION_INFO metadata.

Usage: python scripts/package.py <input.exe> <output.exe> <icon.ico> [version]
"""
import sys, struct, shutil, ctypes as C
from ctypes import wintypes as W

ent, sal, ico_path = sys.argv[1:4]
version = sys.argv[4] if len(sys.argv) > 4 else '0.2.1'

# A PC without the Visual C++ runtime could not start it.
assert b'vcruntime140' not in open(ent, 'rb').read().lower(), 'the executable needs VCRUNTIME140.dll'

shutil.copyfile(ent, sal)
k = C.WinDLL('kernel32', use_last_error=True)
k.BeginUpdateResourceW.restype = W.HANDLE
k.BeginUpdateResourceW.argtypes = [W.LPCWSTR, W.BOOL]
k.UpdateResourceW.argtypes = [W.HANDLE, C.c_void_p, C.c_void_p, W.WORD, C.c_char_p, W.DWORD]
k.EndUpdateResourceW.argtypes = [W.HANDLE, W.BOOL]

h = k.BeginUpdateResourceW(sal, False)
assert h, f'BeginUpdateResourceW failed: {C.get_last_error()}'

def put(rtype, rid, data):
    assert k.UpdateResourceW(h, rtype, rid, 0x409, data, len(data)), f'UpdateResourceW failed: {C.get_last_error()}'

ico = open(ico_path, 'rb').read()
count = struct.unpack('<H', ico[4:6])[0]
group = ico[:6]
for i in range(count):
    entry = ico[6 + 16 * i : 22 + 16 * i]
    size, offset = struct.unpack('<II', entry[8:])
    put(3, i + 1, ico[offset : offset + size])
    group += entry[:12] + struct.pack('<H', i + 1)
put(14, 1, group)

def node(key, value=b'', children=(), is_text=False):
    buf = b'\0' * 6 + (key + '\0').encode('utf-16le')
    buf += b'\0' * (-len(buf) % 4) + value
    for child in children:
        buf += b'\0' * (-len(buf) % 4) + child
    return struct.pack('<HHH', len(buf), len(value) // 2 if is_text else len(value), 1 if is_text else 0) + buf[6:]

s = lambda a, b: node(a, (b + '\0').encode('utf-16le'), is_text=True)
a, b, c = map(int, version.split('-')[0].split('.')[:3])
fixed = struct.pack('<13I', 0xFEEF04BD, 0x10000, a << 16 | b, c << 16, a << 16 | b, c << 16, 0x3F, 0, 0x40004, 1, 0, 0, 0)
put(16, 1, node('VS_VERSION_INFO', fixed, [
    node('StringFileInfo', b'', [
        node('040904b0', b'', [
            s('FileDescription', 'Vein'),
            s('FileVersion', version),
            s('InternalName', 'vein'),
            s('OriginalFilename', 'vein.exe'),
            s('ProductName', 'Vein'),
            s('ProductVersion', version),
        ])
    ]),
    node('VarFileInfo', b'', [
        node('Translation', struct.pack('<HH', 0x409, 1200))
    ])
]))
assert k.EndUpdateResourceW(h, False), f'EndUpdateResourceW failed: {C.get_last_error()}'

data = bytearray(open(sal, 'rb').read())
pe = struct.unpack('<I', data[60:64])[0]
assert data[pe : pe + 4] == b'PE\0\0'
if struct.unpack('<H', data[pe + 92 : pe + 94])[0] == 3:
    data[pe + 92 : pe + 94] = struct.pack('<H', 2)
open(sal, 'wb').write(data)
print(f'packaged {sal} ({len(data)} bytes)')

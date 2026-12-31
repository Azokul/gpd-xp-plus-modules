"""Makes the zip that Magisk wants: python3 scripts/build.py gpd-fan-curve

The zip goes in dist/. Line endings are always LF, because Android chokes on the Windows ones.
"""
import hashlib
import os
import sys
import zipfile

TEXT_EXT = {'.sh', '.prop', '.conf', '.md', '.txt', ''}


def main():
    src = sys.argv[1].rstrip('/\\')
    props = {}
    with open(os.path.join(src, 'module.prop'), encoding='utf-8') as f:
        for line in f:
            if '=' in line:
                k, v = line.strip().split('=', 1)
                props[k] = v
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out_dir = os.path.join(root, 'dist')
    os.makedirs(out_dir, exist_ok=True)
    out = os.path.join(out_dir, f"{props['id']}-{props['version']}.zip")
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
        for dirpath, _, files in os.walk(src):
            for name in sorted(files):
                path = os.path.join(dirpath, name)
                arc = os.path.relpath(path, src).replace(os.sep, '/')
                data = open(path, 'rb').read()
                if os.path.splitext(name)[1] in TEXT_EXT:
                    data = data.replace(b'\r\n', b'\n')
                info = zipfile.ZipInfo(arc, date_time=(2026, 1, 1, 0, 0, 0))
                info.compress_type = zipfile.ZIP_DEFLATED
                info.external_attr = (0o100755 if name.endswith('.sh') or name == 'update-binary' else 0o100644) << 16
                z.writestr(info, data)
    digest = hashlib.sha256(open(out, 'rb').read()).hexdigest()
    print(out)
    print(digest)


if __name__ == '__main__':
    main()

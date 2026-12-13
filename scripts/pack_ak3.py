#!/usr/bin/env python3
"""用现有 AK3 包当模板，换掉 Image 重新打包。

用法:
  python3 pack_ak3.py --template PJZ110_sm8750_6.6.118_AK3.zip \
                      --image /path/to/Image \
                      --out PJZ110_new.zip \
                      [--kernel-string "PJZ110 sm8750 6.6.118 (custom)"]

说明:
  - 保留模板里的 META-INF / tools / anykernel.sh 结构与权限
  - 可选改 anykernel.sh 里的 kernel.string
  - Image 会做一次 ARM64 头检查（偏移 0x38 应为 ARMd）
"""
import argparse, os, shutil, sys, tempfile, zipfile

def check_arm64(path):
    with open(path, 'rb') as f:
        f.seek(0x38)
        magic = f.read(4)
    return magic == b'ARMd'

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--template', required=True)
    ap.add_argument('--image', required=True)
    ap.add_argument('--out', required=True)
    ap.add_argument('--kernel-string', default=None)
    a = ap.parse_args()

    if not os.path.isfile(a.image):
        sys.exit(f'找不到 Image: {a.image}')
    if not check_arm64(a.image):
        print('[!] 警告: 0x38 处不是 ARMd，可能不是 ARM64 Image，继续但请自查', file=sys.stderr)

    tmp = tempfile.mkdtemp(prefix='ak3_')
    try:
        with zipfile.ZipFile(a.template) as z:
            z.extractall(tmp)

        shutil.copy2(a.image, os.path.join(tmp, 'Image'))

        if a.kernel_string:
            ak = os.path.join(tmp, 'anykernel.sh')
            lines = []
            for line in open(ak, encoding='utf-8'):
                if line.startswith('kernel.string='):
                    line = f'kernel.string={a.kernel_string}\n'
                lines.append(line)
            open(ak, 'w', encoding='utf-8').write(''.join(lines))

        out = os.path.abspath(a.out)
        if os.path.exists(out):
            os.remove(out)
        with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
            for root, dirs, files in os.walk(tmp):
                dirs.sort(); files.sort()
                for f in files:
                    p = os.path.join(root, f)
                    rel = os.path.relpath(p, tmp)
                    st = os.stat(p)
                    zi = zipfile.ZipInfo(rel)
                    zi.date_time = (2026, 10, 27, 13, 47, 0)
                    zi.external_attr = (st.st_mode & 0xFFFF) << 16
                    zi.compress_type = zipfile.ZIP_DEFLATED
                    with open(p, 'rb') as fh:
                        z.writestr(zi, fh.read(), compresslevel=9)
        print(f'[+] 输出: {out}  {os.path.getsize(out)} 字节')
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

if __name__ == '__main__':
    main()

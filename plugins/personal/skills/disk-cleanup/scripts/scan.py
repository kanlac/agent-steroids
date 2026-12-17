"""Read-only macOS directory inventory. No file contents are opened."""
import argparse
import ctypes as c
import datetime
import json
import os
from pathlib import Path
import stat
import sys


class AttrList(c.Structure):
    _fields_ = [('count', c.c_uint16), ('reserved', c.c_uint16),
                ('common', c.c_uint32), ('volume', c.c_uint32),
                ('directory', c.c_uint32), ('file', c.c_uint32),
                ('extended', c.c_uint32)]


class Result(c.Structure):
    _layout_ = "ms"
    _pack_ = 1
    _fields_ = [('length', c.c_uint32), ('private', c.c_uint64),
                ('clone', c.c_uint64)]


def apfs_info(path):
    # sys/attr.h: PRIVATESIZE | CLONEID, FSOPT_ATTR_CMN_EXTENDED
    attrs = AttrList(count=5, extended=0x08 | 0x100)
    out = Result()
    if getattrlist(os.fsencode(path), c.byref(attrs), c.byref(out),
                   c.sizeof(out), 0x20) or out.length != c.sizeof(out):
        raise OSError('APFS attributes unavailable')
    return out.private, out.clone


def scan(root, path, apfs):
    stack = [path]
    device = root.stat().st_dev
    seen, clones = set(), {}
    size = private = skipped = 0
    latest = largest = None
    while stack:
        item = stack.pop()
        try:
            info = item.lstat()
            if info.st_dev != device or stat.S_ISLNK(info.st_mode):
                skipped += 1
            elif stat.S_ISDIR(info.st_mode):
                if item.name in ('Mobile Documents', 'CloudStorage'):
                    skipped += 1
                else:
                    stack.extend(item.iterdir())
            elif stat.S_ISREG(info.st_mode) and info.st_ino not in seen:
                if info.st_nlink > 1:
                    seen.add(info.st_ino)
                n = info.st_blocks * 512
                size += n
                if latest is None or info.st_mtime > latest:
                    latest = info.st_mtime
                if largest is None or n > largest[0]:
                    largest = n, str(item.relative_to(root))
                if apfs:
                    unique, clone = apfs_info(item)
                    private += unique
                    key = ('clone', clone) if clone else ('inode', info.st_ino)
                    clones[key] = max(n, clones.get(key, 0))
        except OSError as error:
            skipped += 1
            if skipped <= 3:
                print(item, error, file=sys.stderr)
    stamp = datetime.datetime.fromtimestamp(latest).astimezone() if latest is not None else None
    row = dict(name=path.name, MiB=round(size / 2**20, 3),
               latest=stamp.isoformat(timespec='seconds') if stamp else None,
               largest=largest[1] if largest else None,
               largest_MiB=round(largest[0] / 2**20, 3) if largest else None,
               skipped=skipped)
    if apfs:
        row.update(private_MiB=round(private / 2**20, 3),
                   clone_estimate_MiB=round(sum(clones.values()) / 2**20, 3))
    return row


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('directory', type=Path)
    parser.add_argument('--top', type=int, default=20)
    parser.add_argument('--apfs', action='store_true', help='aggregate the whole directory')
    args = parser.parse_args()
    root = args.directory.expanduser().absolute()
    if root.is_symlink() or not root.is_dir() or args.top < 1:
        parser.error('expected a directory and positive limit')
    if args.apfs:
        getattrlist = c.CDLL(None).getattrlist
    targets = [root] if args.apfs else root.iterdir()
    rows = [scan(root, p, args.apfs) for p in targets]
    rows.sort(key=lambda r: -r['MiB'])
    print(json.dumps(dict(skipped=sum(r['skipped'] for r in rows),
                          entries=rows[:args.top]), ensure_ascii=False, indent=2))

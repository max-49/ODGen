#!/usr/bin/env python3
"""Copy a raw-results tree, keeping every file <= LIMIT bytes unchanged. Larger files (ODGen's verbose
main.log/debug.log on big packages) are replaced by <name>.TRIMMED.txt holding the original size and sha256,
every AWAIT-SYNC decision line, and the first and last 100 lines. Each replacement is listed in <dst>/TRIMMED.tsv.
Usage: trim_copy_raw.py <src dir> <dst dir> [limit_bytes=5000000]"""
import os, sys, hashlib, shutil
src, dst = sys.argv[1], sys.argv[2]; LIMIT = int(sys.argv[3]) if len(sys.argv) > 3 else 5_000_000
rows = []
for root, dirs, files in os.walk(src):
    rel = os.path.relpath(root, src); od = os.path.join(dst, rel); os.makedirs(od, exist_ok=True)
    for f in files:
        p = os.path.join(root, f); size = os.path.getsize(p)
        if size <= LIMIT: shutil.copy2(p, os.path.join(od, f)); continue
        h = hashlib.sha256(); head = []; tail = []; aw = []
        with open(p, 'rb') as fh:
            for i, line in enumerate(fh):
                h.update(line); s = line.decode('utf-8', 'replace').rstrip('\n')
                if i < 100: head.append(s)
                tail.append(s); tail = tail[-100:]
                if 'AWAIT-SYNC' in s: aw.append(s)
        with open(os.path.join(od, f + '.TRIMMED.txt'), 'w') as o:
            o.write(f'original_file={f}\noriginal_bytes={size}\noriginal_sha256={h.hexdigest()}\n')
            o.write(f'await_sync_lines={len(aw)}\n\n## AWAIT-SYNC lines\n' + '\n'.join(aw) + '\n\n## first 100 lines\n' + '\n'.join(head) + '\n\n## last 100 lines\n' + '\n'.join(tail) + '\n')
        rows.append((os.path.join(rel, f), size, h.hexdigest()))
with open(os.path.join(dst, 'TRIMMED.tsv'), 'a') as o:
    for r in rows: o.write('%s\t%d\t%s\n' % r)
print(f'trimmed {len(rows)} files over {LIMIT} bytes')

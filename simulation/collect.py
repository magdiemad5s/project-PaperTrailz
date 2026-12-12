"""Acquire or copy whole files, checking the bytes and logging each action."""
from argparse import ArgumentParser
from datetime import datetime, timezone
from hashlib import file_digest
from pathlib import Path
import csv
import os
import shutil
import subprocess


def now():
    return datetime.now(timezone.utc).isoformat(timespec='microseconds')


def hash_file(path):
    with path.open('rb') as inp:
        return file_digest(inp, 'sha256').hexdigest()


def copy_checked(src, dst, label, log, use_dd=False):
    start = now()
    before = hash_file(src)
    dst.parent.mkdir(exist_ok=True, parents=True)
    if use_dd:
        subprocess.run(['dd', 'if='+str(src), 'of='+str(dst), 'bs=1M',
                        'conv=excl,fsync', 'status=none'], check=True)
    else:
        with src.open('rb') as inp, dst.open('xb') as out:
            shutil.copyfileobj(inp, out)
            out.flush()
            os.fsync(out.fileno())
    after = hash_file(dst)
    if before != after or hash_file(src) != before:
        raise RuntimeError(f'Integrity mismatch during copy to {dst}')
    dst.chmod(0o444)
    data = dict(start_utc=start, verified_utc=now(), exhibit=label, source=str(src),
                destination=str(dst), purpose='acquisition' if 'originals' in dst.parts else 'working copy',
                handler='Codex lab process', method='GNU dd' if use_dd else 'Python shutil',
                size=dst.stat().st_size, sha256_before=before, sha256_after=after)
    new = not log.exists()
    with log.open('a', newline='', encoding='utf-8') as out:
        writer = csv.DictWriter(out, fieldnames=list(data))
        if new:
            writer.writeheader()
        writer.writerow(data)


if __name__ == '__main__':
    parser = ArgumentParser()
    parser.add_argument('exhibit')
    parser.add_argument('source', type=Path)
    parser.add_argument('filename', type=Path)
    parser.add_argument('--dd', action='store_true')
    parser.add_argument('--case', type=Path, default=Path('.'))
    args = parser.parse_args()
    if args.filename.name != str(args.filename):
        parser.error('Use a simple filename inside the exhibit directory')
    originals = args.case / 'evidence' / 'originals'
    work = args.case / 'evidence' / 'working'
    journal = args.case / 'documentation' / 'custody.csv'
    journal.parent.mkdir(parents=True, exist_ok=True)
    original = originals / args.filename
    copy_checked(args.source, original, args.exhibit, journal, args.dd)
    copy_checked(original, work / args.filename, args.exhibit, journal)

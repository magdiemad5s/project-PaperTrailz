"""Check exported SHA-256 records and the two media copies using Python 3."""
from pathlib import Path
import csv
import hashlib
import sys

def digest(path):
    value = hashlib.sha256()
    with path.open('rb') as file:
        for data in iter(lambda: file.read(1024*1024), b''):
            value.update(data)
    return value.hexdigest()

def verify(root):
    with (root / 'documentation/custody.csv').open(encoding='utf-8') as f:
        records = list(csv.DictReader(f))
    for row in records:
        dst = root / row['destination']
        if (row['sha256_before'] != row['sha256_after'] or digest(dst) != row['sha256_before']
            or dst.stat().st_size != int(row['size'])):
            raise RuntimeError(f'Verification failed for {dst.name}')
        print('Verified',row['destination'])
    manifest = root / 'SHA256SUMS.txt'
    if manifest.exists():
        for line in manifest.read_text().splitlines():
            expected, rel = line.split('  ',1)
            if digest(root/rel) != expected:
                raise RuntimeError('Changed file: '+rel)
        print('All checksums verified.')

if __name__ == '__main__':
    verify(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1])

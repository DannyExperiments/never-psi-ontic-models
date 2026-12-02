"""Verify the research artifact manifest and the offline explorer."""
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]


def check_ledger(ledger):
    checked = 0
    for line in ledger.read_text(encoding='utf-8').splitlines():
        expected, name = line.split('  ', 1)
        path = (ROOT / name).resolve()
        assert path.is_relative_to(ROOT), name
        assert sha256(path.read_bytes()).hexdigest() == expected, name
        checked += 1
    return checked


def main():
    count = check_ledger(ROOT / 'SHA256SUMS.txt')
    bundle_ledger = ROOT / 'release' / 'EVIDENCE_BUNDLE.sha256'
    explorer = ROOT / 'visualization' / 'shared-edge-explorer.zip'
    bundle = ROOT / 'release' / 'EVIDENCE_BUNDLE.zip'
    with ZipFile(explorer) as archive:
        assert archive.testzip() is None
        assert archive.read('index.html') == (ROOT / 'visualization' / 'index.html').read_bytes()
    archives = 1
    if bundle.exists() or bundle_ledger.exists():
        count += check_ledger(bundle_ledger)
        with ZipFile(bundle) as archive:
            assert archive.testzip() is None
            for name in archive.namelist():
                assert archive.read(name) == (ROOT / name).read_bytes(), name
        archives += 1
    print(f'Verified {count} checksums and {archives} ZIP archives.')


if __name__ == '__main__':
    main()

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
            archived_ledger = archive.read('SHA256SUMS.txt').decode('utf-8').splitlines()
            expected_members = {'SHA256SUMS.txt'}
            for line in archived_ledger:
                expected, name = line.split('  ', 1)
                assert name not in expected_members, name
                assert sha256(archive.read(name)).hexdigest() == expected, name
                expected_members.add(name)
            assert set(archive.namelist()) == expected_members
        archives += 1
    print(f'Verified {count} checksums and {archives} ZIP archives.')


if __name__ == '__main__':
    main()

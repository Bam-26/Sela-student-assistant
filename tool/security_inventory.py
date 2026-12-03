"""Read-only source/history inventory. Never prints or saves matched secrets."""
from pathlib import Path
from datetime import date
import json
import re
import subprocess

root = Path(__file__).resolve().parents[1]

def git(*args):
    return subprocess.check_output(['git', *args], cwd=root)

patterns = {
    'private_key': re.compile(rb'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'),
    'google_key': re.compile(rb'AIza[0-9A-Za-z_-]{30,}'),
    'vendor_key': re.compile(rb'\bsk-(?:proj-|ant-)?[A-Za-z0-9_-]{30,}'),
    'github_token': re.compile(rb'\b(?:ghp_|github_pat_)[A-Za-z0-9_]{30,}'),
    'aws_access_key': re.compile(rb'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'),
}

def scan(data, location):
    if b'\0' in data:
        return []
    return [dict(location=location, kind=name, line=data.count(b'\n', 0, match.start())+1)
            for name, pattern in patterns.items() for match in pattern.finditer(data)]

files = git('ls-files', '--cached', '--others', '--exclude-standard', '-z').decode().split('\0')
source_findings = []
source_count = 0
for name in files:
    path = root / name
    if not name or not path.is_file() or path.stat().st_size > 5 * 1024 * 1024:
        continue
    source_count += 1
    source_findings.extend(scan(path.read_bytes(), name))

history_findings = []
history_count = 0
skipped_large = 0
objects = git('rev-list', '--objects', 'HEAD').decode().splitlines()
# Only this branch's reachable history, never other experiment branches.
proc = subprocess.Popen(['git', 'cat-file', '--batch'], cwd=root,
                        stdin=subprocess.PIPE, stdout=subprocess.PIPE)
for entry in objects:
    parts = entry.split(' ', 1)
    if len(parts) != 2:
        continue
    oid, name = parts
    proc.stdin.write((oid+'\n').encode()); proc.stdin.flush()
    header = proc.stdout.readline().decode().split()
    if len(header) != 3:
        continue
    size = int(header[2])
    if size > 5 * 1024 * 1024:
        skipped_large += 1
        remaining = size
        while remaining:
            remaining -= len(proc.stdout.read(min(remaining, 65536)))
        proc.stdout.read(1)
        continue
    content = proc.stdout.read(size); proc.stdout.read(1)
    if header[1] != 'blob':
        continue
    history_count += 1
    history_findings.extend(scan(content, f'{oid[:12]}:{name}'))
proc.stdin.close(); proc.wait()

lock = (root / 'pubspec.lock').read_text(encoding='utf-8')
packages = []
for name, block in re.findall(r'^  ([a-zA-Z0-9_]+):\n(.*?)(?=^  [a-zA-Z0-9_]+:|^sdks:|\Z)', lock, re.M | re.S):
    version = re.search(r'^    version: "([^"]+)"', block, re.M)
    if version and re.search(r'^    source: hosted$', block, re.M):
        packages.append({'name': name, 'version': version.group(1)})

report = {
    'date': date.today().isoformat(),
    'scope': 'Current tracked/untracked nonignored source and HEAD-reachable text blobs; 5 MiB cap per file/blob; no binary/archive decoding',
    'source_files': source_count, 'history_blobs': history_count, 'skipped_large_history_objects': skipped_large,
    'source_candidates': source_findings, 'history_candidates': history_findings,
    'hosted_packages': packages,
}
destination = root / '.dart_tool' / 'security-audit'
destination.mkdir(parents=True, exist_ok=True)
(destination / 'inventory.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
print(json.dumps({key: report[key] for key in ['source_files', 'history_blobs', 'skipped_large_history_objects', 'source_candidates', 'history_candidates']}, indent=2))
print(f'Hosted dependencies inventoried: {len(packages)}')

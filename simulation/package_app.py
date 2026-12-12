"""Create the installable Splunk archive from the dashboard and verified CSV."""
from pathlib import Path
import csv, tarfile
from xml.etree import ElementTree as ET

def package(root):
    directory = root / 'splunk/papertrailz'
    with (directory/'lookups/ptz_events.csv').open(encoding='utf-8') as file:
        events=list(csv.DictReader(file))
    if not events or len({r['run_id'] for r in events}) != 1:
        raise ValueError('Expected one completed run')
    form = ET.parse(directory/'default/data/ui/views/case_review.xml')
    searches = form.findall('.//query')
    if len(searches) != 7 or not all(s.text.startswith('| inputlookup ptz_events.csv') for s in searches):
        raise ValueError('Dashboard panel source is incomplete')
    def package_metadata(member):
        member.uid = member.gid = 0
        member.uname = member.gname = ''
        member.mode = 0o755 if member.isdir() else 0o644
        return member
    with tarfile.open(root/'splunk/PaperTrailz.spl','w:gz') as app:
        app.add(directory,arcname='papertrailz',filter=package_metadata)

if __name__ == '__main__':
    package(Path(__file__).resolve().parents[1])

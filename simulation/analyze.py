"""Reconcile the lab observations independently and create the dashboard source."""
import argparse
import base64
import csv
from datetime import datetime
from hashlib import file_digest
import json
from pathlib import Path
from zoneinfo import ZoneInfo

from PIL import Image
import zxingcpp

LOCAL = ZoneInfo('Asia/Amman')
OFFICIAL, ALTERNATE = '/books', '/meals'


def check(ok, msg):
    if not ok:
        raise ValueError(msg)


def digest(file):
    with file.open('rb') as f:
        return file_digest(f, 'sha256').hexdigest()


def read_rows(path):
    return [json.loads(s) for s in path.read_text().splitlines() if s.strip()]


def time_of(row):
    value = datetime.fromisoformat(row['timestamp'])
    check(value.utcoffset() is not None, 'Missing time zone')
    return value


def decode(path):
    with Image.open(path) as img:
        code = zxingcpp.read_barcode(img)
    check(code and code.valid, f'Undecodable {path}')
    return code.text


def validate_media(root):
    work = root / 'evidence/working'
    export = root / 'investigation/export'
    approval = (export / 'Approval.txt').read_text().split('SHA-256: ')[1].split()[0]
    approved = export / 'Autopsy-approved.png'
    check(digest(approved) == approval == digest(export / 'Approved.png'), 'Approval mismatch')
    check(digest(export / 'Draft.png') != approval, 'Draft matches approved copy')
    url = decode(approved)
    check(decode(work / 'E02-print-render.jpg') == url, 'Different QR on render')
    return url


def reconcile(folder, link_id):
    redirects = read_rows(folder / 'E03-redirects.jsonl')
    changes = read_rows(folder / 'E04-changes.jsonl')
    client = read_rows(folder / 'E06-client.jsonl')
    check(len(changes) == 2, 'Expected exactly one pair of edits for this case')
    check([(r['old_destination'], r['new_destination']) for r in changes] ==
          [(OFFICIAL, ALTERNATE), (ALTERNATE, OFFICIAL)], 'Unexpected mapping')
    start, end = map(time_of, changes)
    check(start < end, 'Edit order invalid')
    events = sorted(changes+redirects, key=time_of)
    check(len({r['run_id'] for r in events+client}) == 1, 'Mixed runs')
    check({r['link_id'] for r in events} == {link_id}, 'Link mismatch')
    check(len({r['event_id'] for r in events}) == len(events), 'Duplicate server event')
    observed = {r['request_id']:r for r in client}
    check(len(observed) == len(client) == len(redirects), 'Request or client count mismatch')
    check(set(observed) == {r['request_id'] for r in redirects}, 'Unpaired request IDs')
    rows = []
    for event in events:
        t = time_of(event)
        local = t.astimezone(LOCAL)
        row = dict(event, epoch=t.timestamp(), amman=local.strftime('%Y-%m-%d %H:%M:%S.%f'),
                   minute=local.strftime('%Y-%m-%d %H:%M'))
        if event['event_type'] == 'redirect':
            receipt = observed[event['request_id']]
            expected = ALTERNATE if start <= t < end else OFFICIAL
            check(event['destination'] == receipt['location'] == expected, 'Destination conflict')
            check(event['status'] == receipt['status'] == 302, 'Unexpected response')
            check(time_of(receipt) >= t, 'Client timestamp predates request')
            row.update(client_label=receipt['label'], client_timestamp=receipt['timestamp'],
                       received_location=receipt['location'], period='during' if start<=t<end
                       else 'before' if t<start else 'after')
        else:
            check(event['event_type'] == 'change', 'Unknown event type')
        rows.append(row)
    counts = {phase:sum(r.get('period')==phase for r in rows) for phase in ['before','during','after']}
    check(all(counts.values()), 'Need observations before, during, and after')
    captures = {r['label']:r for r in client if r['label']!='http-probe'}
    check({key:r['location'] for key,r in captures.items()} ==
          {'baseline':OFFICIAL, 'student':ALTERNATE, 'organizer':OFFICIAL}, 'Capture mismatch')
    result = dict(run=events[0]['run_id'], link=link_id, requests=len(client), counts=counts,
                  duration_seconds=(end-start).total_seconds(), client_matches=len(observed),
                  first_edit=start.astimezone(LOCAL).isoformat(),
                  restored=end.astimezone(LOCAL).isoformat(),
                  observations_seconds=(time_of(captures['organizer'])-time_of(captures['student'])).total_seconds(),
                  captures=captures)
    return rows, result


def build(root):
    for item in (root / 'evidence/originals').iterdir():
        check(digest(item)==digest(root/'evidence/working'/item.name), item.name+' copy changed')
    url = validate_media(root)
    rows, result = reconcile(root/'evidence/working',url.rsplit('/',1)[-1])
    result['url'] = url
    path = root / 'splunk/papertrailz/lookups/ptz_events.csv'
    path.parent.mkdir(exist_ok=True,parents=True)
    fields = ['run_id','event_id','event_type','timestamp','epoch','amman','minute','link_id',
              'request_id','destination','status','client_label','client_timestamp',
              'received_location','period','actor','old_destination','new_destination','source']
    with path.open('w',newline='',encoding='utf-8') as out:
        writer = csv.DictWriter(out,fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)
    (root/'investigation/results.json').write_text(json.dumps(result,indent=2)+'\n')
    template = Path(__file__).with_name('review.html').read_text()
    payload = json.dumps(dict(rows=rows,results=result)).replace('<',r'\u003c')
    def embed(path):
        return 'data:image/png;base64,' + base64.b64encode(path.read_bytes()).decode('ascii')
    screenshots = {label:embed(root/'evidence/working'/f'E05-{label}.png')
                   for label in ['baseline','student','organizer']}
    template = template.replace('@@LOGO@@',embed(root/'branding/PaperTrailz_Logo.png'))
    template = template.replace('/*IMAGES*/',json.dumps(screenshots))
    (root/'Dashboard.html').write_text(template.replace('/*DATA*/',payload),encoding='utf-8')
    print(json.dumps(result,indent=2))


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('case',type=Path,nargs='?',default=Path('.'))
    build(parser.parse_args().case)

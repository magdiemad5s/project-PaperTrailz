"""Capture a completed session from run_case.py, preserving each file byte for byte."""
from pathlib import Path
import argparse
from collect import copy_checked
from analyze import reconcile, validate_media

FILES = [('E03','redirects.jsonl'),('E04','changes.jsonl'),('E05','baseline.png'),
         ('E05','student.png'),('E05','organizer.png'),('E06','client.jsonl')]

def acquire(folder, case):
    original = case/'evidence/originals'
    working = case/'evidence/working'
    journal = case/'documentation/custody.csv'
    for exhibit, name in FILES:
        if not (folder/name).is_file():
            raise FileNotFoundError(folder/name)
        for target in (original, working):
            if (target/(exhibit+'-'+name)).exists():
                raise FileExistsError('Use a new case directory for a new run.')
    journal.parent.mkdir(parents=True,exist_ok=True)
    for exhibit, name in FILES:
        target = exhibit+'-'+name
        copy_checked(folder/name, original/target, exhibit, journal)
        copy_checked(original/target, working/target, exhibit, journal)
    # Validate the separately logged HTTP responses, independent of the dashboard.
    link = validate_media(case).split('/')[-1]
    _, summary = reconcile(working,link)
    print(summary)

if __name__ == '__main__':
    p = argparse.ArgumentParser()
    p.add_argument('captured', type=Path)
    p.add_argument('case', type=Path,nargs='?',default=Path('.'))
    args = p.parse_args()
    acquire(args.captured,args.case)

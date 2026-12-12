"""PaperTrailz local redirect service. Changes are available only to the lab driver."""
import argparse
import json
import os
from datetime import datetime, timezone
from pathlib import Path
from threading import Lock
from uuid import uuid4

from flask import Flask, abort, make_response, render_template

HOST = '127.0.0.1'
PORT = 8765
BASE = f'http://{HOST}:{PORT}'
LINK = '7K2'
SHORT = f'{BASE}/r/{LINK}'
OFFICIAL = '/books'
ALTERNATE = '/meals'

PAGES = {
    OFFICIAL: dict(theme='official', campaign='TEXTBOOK FUND', title='Books for every desk',
                   description='A course book can cost a week of groceries. Help stock the lending library so students can borrow one for the term.',
                   support='The library lends each donated book to a new reader every term.',
                   illustration='Stack of three library books'),
    ALTERNATE: dict(theme='alt', campaign='MEAL FUND', title='Lunch between lectures',
                    description='A full day on campus calls for a good meal. This fund covers lunch vouchers at the student café.',
                    support='Students can redeem a voucher for one hot lunch at the café.',
                    illustration='Lunch bowl with two leaves'),
}


def timestamp():
    return datetime.now(timezone.utc).isoformat(timespec='microseconds')


def append_event(path, event):
    with path.open('a', encoding='utf-8') as stream:
        stream.write(json.dumps(event, separators=(',', ':')) + '\n')
        stream.flush()
        os.fsync(stream.fileno())


class Lab:
    def __init__(self, folder):
        folder.mkdir(parents=True, exist_ok=False)
        self.folder = folder
        self.run_id = 'ptz-' + uuid4().hex[:12]
        self.destination = OFFICIAL
        self.lock = Lock()
        self.app = Flask(__name__)
        self.app.add_url_rule('/r/<link>', 'visit', self.visit)
        for path in PAGES:
            self.app.add_url_rule(path, path, self.page, defaults={'path': path})

    def event(self, kind):
        return dict(timestamp=timestamp(), run_id=self.run_id, event_id=uuid4().hex,
                    event_type=kind, link_id=LINK)

    def change(self, new_path):
        if new_path not in PAGES:
            raise ValueError('Unknown local campaign')
        with self.lock:
            if new_path == self.destination:
                raise ValueError('Mapping already active')
            event = self.event('change')
            event.update(actor='campaign-admin', old_destination=self.destination,
                         new_destination=new_path, source='lab-driver')
            append_event(self.folder / 'changes.jsonl', event)
            self.destination = new_path
            return event

    def visit(self, link):
        if link != LINK:
            abort(404)
        with self.lock:
            event = self.event('redirect')
            event.update(request_id=uuid4().hex, destination=self.destination, status=302)
            response = make_response('', 302)
            response.headers.update({'Location': self.destination, 'Cache-Control': 'no-store',
                                     'X-Request-ID': event['request_id']})
            append_event(self.folder / 'redirects.jsonl', event)
            return response

    @staticmethod
    def page(path):
        return render_template('campaign.html', **PAGES[path])


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Serve a fresh local campaign preview')
    parser.add_argument('new_directory', type=Path)
    args = parser.parse_args()
    Lab(args.new_directory).app.run(host=HOST, port=PORT, debug=False)

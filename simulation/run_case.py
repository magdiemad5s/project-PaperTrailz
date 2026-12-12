"""Run a real, timed local exercise. Every run must use a new output folder."""
import argparse
from http.client import HTTPConnection
from pathlib import Path
import random
import shutil
import threading
import time

from playwright.sync_api import sync_playwright
from werkzeug.serving import make_server
from service import Lab, HOST, PORT, SHORT, LINK, BASE, OFFICIAL, ALTERNATE, append_event, timestamp


def exercise(folder, fast=False):
    seconds = 1 if fast else 60
    lab = Lab(folder)
    server = make_server(HOST, PORT, lab.app)
    worker = threading.Thread(target=server.serve_forever, daemon=True)
    worker.start()
    print(f'{timestamp()} {lab.run_id} {"smoke test" if fast else "timed experiment"}', flush=True)

    def observe(headers, status, label, expected):
        event = dict(timestamp=timestamp(), run_id=lab.run_id, label=label,
                     request_id=headers['x-request-id'], status=status,
                     location=headers['location'])
        append_event(folder / 'client.jsonl', event)
        if status != 302 or event['location'] != expected:
            raise RuntimeError(f'Unexpected redirect: {event}')

    def probe(expected):
        conn = HTTPConnection(HOST, PORT, timeout=5)
        try:
            conn.request('GET', f'/r/{LINK}')
            response = conn.getresponse()
            response.read()
            observe({k.lower(): v for k, v in response.getheaders()}, response.status,
                    'http-probe', expected)
        finally:
            conn.close()

    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(executable_path=shutil.which('chromium') or None)
            print('Chromium', browser.version, flush=True)
            page = browser.new_page(viewport={'width': 1360, 'height': 830})
            def capture(label, expected):
                with page.expect_response(lambda res: res.url == SHORT) as captured:
                    page.goto(SHORT, wait_until='load')
                observe(captured.value.headers, captured.value.status, label, expected)
                assert page.url == BASE + expected
                page.screenshot(path=str(folder / (label + '.png')), full_page=True)
                print(timestamp(), label, page.url, flush=True)

            capture('baseline', OFFICIAL)
            for _ in range(3):
                time.sleep(0.05 if fast else 3)
                probe(OFFICIAL)
            start = time.monotonic()
            print(lab.change(ALTERNATE), flush=True)

            def wait_until(offset):
                time.sleep(max(0, start + offset * seconds - time.monotonic()))

            # Generate traffic on a controlled schedule. Only observed responses count.
            rng = random.Random(712)
            times = [minute + rng.uniform(.03, .94) for minute in range(17)
                     for _ in range(rng.randint(1, 5))]
            student = 5 + 1/3
            times = [t for t in times if abs(t - student) > .08]
            for offset in sorted(times + [student]):
                wait_until(offset)
                if offset == student:
                    capture('student', ALTERNATE)
                else:
                    probe(ALTERNATE)
            wait_until(17)
            print(lab.change(OFFICIAL), flush=True)
            for offset in [17.05, 17.17]:
                wait_until(offset)
                probe(OFFICIAL)
            wait_until(student + 12)
            capture('organizer', OFFICIAL)
            browser.close()
        print(timestamp(), 'Run complete', flush=True)
    finally:
        server.shutdown()
        server.server_close()
        worker.join()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('new_directory', type=Path)
    parser.add_argument('--fast', action='store_true', help='Smoke test, one second per scenario minute')
    args = parser.parse_args()
    exercise(args.new_directory, args.fast)

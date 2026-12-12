# Reproduce the experiment in a separate folder

The captured files in this package belong to one completed run. Preserve them and work in a separate copy of the project. Run commands from the project root. The short link is http://127.0.0.1:8765/r/7K2. Both paths are inert local information pages. The configuration change comes from the driver inside the process. There is no public administration interface.

## Environment

Use Python 3.12, a virtual environment and the packages listed in requirements.txt. Install Chromium for Playwright, or provide the system chromium executable on PATH. Windows users may need the tzdata package for Asia/Amman. A web browser is sufficient for the saved HTML dashboard.

```sh
python -m venv .venv
source .venv/bin/activate
python -m pip install -r simulation/requirements.txt
python -m playwright install chromium
```

On Windows use the virtual environment's Scripts/Activate.ps1 in PowerShell. The alternate disk creation script is for Linux with dosfstools and mtools. FTK Imager can acquire separately prepared real training media on Windows.

## Run modes

Choose a new output path for each command. Run only one server at a time on port 8765.

```sh
python simulation/service.py preview-log
```

Open the short URL above to check the textbook page. Stop the preview server with Ctrl+C before running a new experiment. The preview starts with the official mapping.

```sh
python simulation/run_case.py smoke-test --fast
python simulation/run_case.py timed-capture
```

The optional smoke test uses one second per planned minute. Keep its outputs separate. The full run takes about 17½ minutes. The driver records the baseline, changes the mapping, requests the URL with a browser at about 5 minutes 20 seconds, restores the mapping at 17 minutes, and performs the organizer check 20 seconds later. Other scheduled probes capture the first response only. The request schedule uses a fixed seed. All actual times and response identifiers come from the run.

## Create fresh exhibits

The supplied package is already complete. For a new case, create a clean case folder, copy in simulation, branding and the splunk/papertrailz app source, and run the commands from there. Avoid reusing old results. Collection rejects pre-existing evidence files. Keep source and derivative files in separate folders.

```sh
python simulation/make_artwork.py assets/poster
bash simulation/create_media.sh assets/poster source.fat
python simulation/collect.py E01 source.fat E01-CampusHope.dd --dd
python simulation/render_print.py assets/poster print-render.jpg
python simulation/collect.py E02 print-render.jpg E02-print-render.jpg
```

Open the verified working image in Autopsy. Save an export as investigation/export/Autopsy-approved.png. Separately export the two PNGs and approval note to investigation/export/Approved.png, Draft.png and Approval.txt. The Sleuth Kit alternative uses `fls -r -p evidence/working/E01-CampusHope.dd` and `icat evidence/working/E01-CampusHope.dd INODE > OUTPUT` on Linux. Read the current inode numbers from fls. Use CyberChef on the approved PNG and rendered print. Record both results. The analyst script verifies them independently with ZXing-C++.

After the timing run has finished, collect it once and generate the new derived files. The commands below expect the fresh case root, with the paths described above. Any new evidence requires a new custody record, manifest, results review and validation.

```sh
python simulation/import_run.py timed-capture
python simulation/analyze.py
python simulation/package_app.py
python simulation/verify_case.py
```

The analyzer requires exactly two edits for this exercise and a one-to-one correspondence between request IDs and receipts. Investigate exceptions against the raw files if an integrity check fails. The Splunk app assumes a single run and the same short identifier and two paths. Update its searches if those design choices change.

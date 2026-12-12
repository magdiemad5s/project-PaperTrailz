> Planning archive from 7 December 2026. For the measured run and current files, see the [project README](../README.md).

# Project PaperTrailz

**Digital Forensics · solo project · case PTZ-01 · primary tool: Splunk**

A student scans a donation poster at a university charity fair and lands on an unfamiliar page. Twelve minutes later an organizer scans the same poster and sees the official campaign. How could both accounts be accurate? The investigation follows a printed QR code from the design team's files to the web service that chose its destination.

**Handoff status, 7 December 2026.** The proposal and branding are prepared. The case is a planned, authorized local simulation. This handoff contains no acquired disk image, observed redirects, measured outage, verified request count, completed investigation, or evidence of a real fraud. Instructor approval, successful submission, and availability of Splunk as the group's primary tool have not been confirmed here.

[Download the final one-page English proposal](../proposal/PaperTrailz_Solo_Proposal.pdf). It has fillable student name and ID fields. Fill the personal copy for the learning platform. The repository copy is blank.

## What the investigation should answer

1. Does the code on the photographed poster encode the same URL as the artwork approved for printing?
2. For that link, which destination did the server issue before, during, and after the reported incident? When did the mapping change and when was it restored?
3. How many recorded requests received the alternate URL? Which account appears on the mapping-change entry, if the logs capture it?

Two explanations guide the investigation: someone might have replaced the printed code, or the service might have changed the destination behind the original short link. Matching codes establish what was on the photographed poster when photographed. They do not rule out changes at other locations or times. The organizer's decision is whether to replace posters, fix the redirect, or investigate further.

## Proposed lab and evidence

Use a dedicated lab USB or virtual disk, a fictional print approval, a locally resolvable short URL, and two harmless local pages. Make no connection to a real donation system. Use the operating system, permissions, hardware, and tool versions actually available to the student. A phone scanning a localhost URL points to the phone itself; use an address reachable on the lab network or decode the photo offline and request the URL from a lab client.

| Evidence | Prepare and collect | Examine |
| --- | --- | --- |
| E01 · media image | Create an approved poster containing a working QR code, a plausible earlier draft, and a mock print approval naming the approved file and its SHA-256. Put them on the lab medium. Use FTK Imager to acquire a raw image to another drive and verify acquisition. | Open a verified working copy in Autopsy. Locate the approval, export the candidate PNG, and compare its byte hash with the approved hash using PowerShell Get-FileHash. |
| E02 · field photograph | Print the approved artwork and photograph the actual print. Keep the original photo. A screenshot of the unexpected page, if collected, is a separate exhibit with its own ID. | In CyberChef, run **Parse QR Code** on the exported artwork and the photo. Compare their decoded URLs. The photo and artwork will normally have different file hashes. Use the short-link identifier from the photograph for the server search. |
| E03 · service logs | Configure the service to log mapping edits AND the destination actually returned for each redirect. Make controlled requests before the change, during it, and after restoration. Collect the original log export. | Import a working copy into Splunk. Check time parsing, filter by the decoded identifier, order events, and count requests returned to the alternate destination. |

**Illustrative rehearsal only.** One draft used link ID `7K2`, a mapping change at 13:07, a student's observation at 13:18, restoration at 13:24, and the organizer's check at 13:30, all in Amman time. The planned change lasts 17 minutes. Obtain the actual interval from observed edit and restoration events. No grades, losses, donations, named culprits, or observed counts were supplied. A clean screenshot taken later cannot reconstruct the earlier response.

## How to build the demonstration

1. **Set up the service first.** Give the short URL a stable ID. For mapping changes, record timestamp with offset, link ID, account, old destination, and new destination. For requests, record timestamp, link ID, request ID, response status, and exact destination returned. An HTTP 302 alone does not identify the destination. Configure these fields *before* the exercise. Use fictional data and a fresh run identifier or clean index for each rehearsal.
2. **Make the artwork and paper trail.** Generate a scannable QR code, place it on the poster, and export a PNG without altering the encoded URL. Calculate the file's SHA-256, record it in the mock approval, then create the lab medium and field photo. Use the logo files here for branding; the folded-Z symbol is not a QR code. Tools used to prepare the QR, poster, or service should be recorded once selected.
3. **Collect and preserve.** FTK Imager → Create Disk Image → select the dedicated lab device by model/capacity → Raw (dd) → output on a separate drive. Preserve the acquisition report, original image, photo, and logs. Hash each evidence file at collection and verify before and after transfer. Analyze working copies. A file-hash example is `Get-FileHash -Algorithm SHA256 -LiteralPath '.\approved-poster.png'`. Record the real values; never copy example hashes.
4. **Run the investigation in order.** Autopsy identifies what was approved. CyberChef supplies the link found on the photographed print. Splunk supplies the sequence and the number of recorded redirects. If a photo fails to decode, preserve it, document any crop or normalization performed on a derivative, and rehearse on the presentation machine. If a log field is missing, report that limitation or run a new, separately labeled experiment.
5. **Explain the result.** Link each finding to a file, artifact, event ID, or screenshot. An audit entry identifies an account. Additional evidence would be needed to identify a human, establish intent, prove a browser loaded the next page, or confirm a payment. A request count may include repeat scans and automated clients.

### Splunk search examples

These are proposed searches for a local JSON log schema, not queries validated against collected evidence. Substitute the actual index, field names, link ID, destinations, and observed time range. Use the time picker for the relevant run; include records on both sides of the two edits when showing the timeline.

```spl
index=qr_lab link_id="7K2"
| sort 0 _time
| table _time event_type request_id link_id actor old_destination new_destination status destination
```

For the exposure count, set the window from the actual change up to restoration, and filter on the destination that was served. For example, with one populated unique request ID per request:

```spl
index=qr_lab link_id="7K2" event_type="redirect" destination="http://alternate.example.test/fair"
| stats count AS log_rows dc(request_id) AS distinct_requests
```

Check repeated or missing IDs and duplicate imports before reporting either number. Save search settings, time zone, original events, and the query alongside the screenshot.

## Evidence records and deliverables

For each exhibit, keep ID, description, source, collection time and zone, method, tool/version, file path and SHA-256. For each custody entry, record handler, time, action, purpose, storage location or transfer, and verification result. Save acquisition settings, exported files, unaltered source logs, derived tables, screenshots, and a chronological investigation journal. Keep private identifiers out of public copies.

The announcement allows one or two students. This project is individual. The proposal needs the student's name, tools, case outline, and demonstration plan. Declare all tools. Primary tools cannot repeat across groups; complete proposals are considered in submission order and approved by the instructor. The course list gives tool descriptions; the written rules do not say that only listed tools may be proposed.

- **Presentation:** 12–15 slides including title and references. The session is 20–25 minutes: 8–10 minutes explanation, 10–12 minutes live demo, 2–3 minutes questions. Cover tool developer, installed version, official source, uses, evidence types, setup and operation, strengths, limits, settings, and comparison with at least one alternative. Compare Splunk with a local PowerShell log query on the same fields if useful. Cite the tool documentation actually used.
- **Report:** 2–3 pages covering the case, methodology, tools, evidence and hashes, findings, conclusions, and limitations. Attach evidence records, custody and hash logs outside the page count. Prepare project files, presentation, evidence, supporting documents and investigation steps. Test the full run on the presentation device and prepare a backup video.
- **Submission:** the printed announcement gives 12 November 2026 for the idea and final delivery on presentation day. The student reported a later idea request and a 30 December final deadline. Verify current dates in the learning platform. Each student submits from their own account. Ensure the instructor can access any submitted GitHub link or upload all files directly.
- **Rubric:** presentation quality 15, technical depth 15, practical demonstration 25, case/tool integration 10, evidence and report 15, questions 10, time and organization 5, teamwork or individual task management 5. Total divided by 10.
- **Course conduct:** only authorized training data and environments. Cite sources, avoid plagiarism, disclose AI assistance according to course policy, and be prepared to explain the work personally.

## Handoff to a local LLM

Start from this README and the proposal PDF. The first open task is a small pilot: test a real printed QR photo, then confirm the local service records its destination and each setting change. Next rehearse acquisition and export. Record real versions, configurations and measured results before drafting findings. The deliverables above are pending until files or a journal show otherwise. Preserve actual outcomes if they differ from the script.

**Technical skills to carry forward:** disk acquisition and verifying copies; file search and export in Autopsy; distinguishing byte identity from decoded QR content; PNG and photo handling; HTTP redirects and structured request/change logs; Splunk timestamp extraction and SPL; SHA-256, chain of custody, and explaining the limits of attribution. The three-tool live chain is Autopsy → CyberChef → Splunk. FTK Imager and PowerShell support acquisition and integrity verification. ZBar was the earlier proposed QR decoder; CyberChef is the selected one.

**Writing and design decisions:** English, neutral voice, short direct steps, one-page proposal, fillable solo name/ID fields. The project uses the original folded-Z symbol, navy and cobalt, alongside the PaperTrailz wordmark. Use ample whitespace, a clear heading hierarchy, consistent alignment, and readable contrast. Keep the PDF's removed sources footer and disclosure line out of that layout. Keep references and an accurate AI-use record here and in later deliverables as course policy requires. The proposal has a concise case question rather than a personal opinion section. Proposed oral opening: “At 1:18 a student saw the wrong page. Twelve minutes later the organizer scanned the same poster and reached the official page. How could both be right?”

The project can proceed offline from these design notes. The earlier writing pass used [No AI Slop](https://github.com/petergyang/no-ai-slop) for concrete language, [Taste Skill](https://github.com/Leonxlnx/taste-skill) for layout and typography, and [UI/UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) for hierarchy and contrast, with Apple-inspired restraint. These are optional authoring aids. The final forensic methods must be supported by actual tool behavior.

### Brainstorming archive

The chosen case was previously called *The QR Code That Changed After It Was Printed* and *The 17-Minute Redirect*. Naming alternatives included Switchback, Parallax, Papertrail, and Detour. The student's final choice is **Project PaperTrailz**. Earlier presentation line: “One poster. Two destinations. Seventeen minutes.”

| Earlier idea | Clue and proposed tools |
| --- | --- |
| Deleted club budget | FTK Imager + Autopsy. Recover a deleted spreadsheet from a lab medium and compare it with a pre-deletion approval hash. |
| Exam leak that wasn't | Wireshark exports a PDF from a lab HTTP transfer; Autopsy locates same-name exam and practice PDFs; hashes determine which traveled. |
| Photograph predating an accident | ExifTool checks the submitted photo; Autopsy recovers an earlier photograph from a previously archived card showing the same serial and damage. |
| Midnight scoreboard login | Event Viewer and Plaso align a batch logon, scheduled task and file update to investigate a supposed interactive login. |
| Late hackathon upload | Wireshark plus Splunk correlate request IDs and reference-clock events to test a clock discrepancy. |
| Contract with an earlier price | pdfresurrect extracts incremental PDF revisions, pdftotext compares 4,800 vs 8,400 JOD, Hashdeep records file integrity; depends on the editor preserving revisions. |
| Drone at the wrong building | ExifTool reads capture times and a calibration photo; QGIS maps the corrected time to the simulated flight track. |
| One ticket at two gates | DB Browser for SQLite plus Splunk separate scan IDs, request IDs, and retry events in a fictional gate dataset. |
| Broken robotics trophy | Autopsy finds job receipt and two G-code candidates; SQLite queue hash identifies the submitted file; PrusaSlicer G-code Viewer compares stem walls. |

These alternatives remain planning notes. Earlier coursework covered Autopsy disk-image flag finding (Lab 1), Rhino Hunt USB/hash extraction (Lab 2), memory analysis with Autopsy/Volatility (Lab 3), Rhino Hunt Wireshark/Telnet/FTP analysis (Lab 4), and classifying traffic and extracting evidence-backed IOCs from PCAPs (Lab 5). PaperTrailz starts from familiar disk analysis and adds an independent field photograph and redirect-service history. The student shared [Phoenix](https://github.com/ameezo/phoenix) and a [DNS redirection project](https://github.com/93he/DNS-Redirection-Malware-Simulation-Digital-Evidence-Collection) as examples.

## Assets and references

- [Original folded-Z logo](../branding/PaperTrailz_Logo.png), [wordmark](../branding/PaperTrailz_Wordmark.png), [combined forensic header](../branding/PaperTrailz_Forensic_Logo.png). The combined header retains the planned 17-minute subtitle.
- [Dorset Council's warning about fraudulent QR stickers](https://www.dorsetcouncil.gov.uk/news/public-warning-scam-qr-code-stickers-found-on-parking-machines) supports the physical replacement hypothesis. [Bitly's documentation on changing a QR destination](https://support.bitly.com/hc/en-us/articles/7995084842765-How-do-I-redirect-a-Bitly-Code) supports the server-side mechanism. Neither is evidence from the lab.
- [Autopsy data sources](https://sleuthkit.org/autopsy/docs/user-docs/4.23.0/ds_page.html), [CyberChef Parse QR Code source](https://github.com/gchq/CyberChef/blob/master/src/core/operations/ParseQRCode.mjs), [Splunk documentation](https://help.splunk.com/), [FTK Imager](https://www.exterro.com/ftk-product-downloads/ftk-imager), [PowerShell Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash).

## AI assistance

ChatGPT helped brainstorm and refine the case, draft and edit the proposal and repository handoff, and generate the logo and wordmark. The student selected the project name and directed the revisions. The experimental work and measured findings remain to be completed and documented. Update this disclosure to reflect any subsequent assistance and follow any additional course-specific instructions.

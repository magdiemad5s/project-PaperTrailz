# <img src="branding/PaperTrailz_Logo.png" width="36" alt=""> PaperTrailz · The charity poster case

**Digital forensics lab · PTZ-01 · 12 December 2026 · Amman, Jordan**

[Download the current lab](https://github.com/magdiemad5s/project-PaperTrailz/archive/refs/heads/main.zip) · [Presentation](presentation/PaperTrailz-Presentation.pptx) · [Forensic report](report/PaperTrailz-Report.pdf) · [Fillable worksheet](investigation/PaperTrailz-Worksheet.pdf) · [Autopsy](#part-1-autopsy) · [CyberChef](#part-2-cyberchef) · [Splunk](#part-3-splunk-enterprise)

## The incident

A student scans a poster for the CampusHope textbook fund at a university charity fair. A page advertising meal vouchers opens. About twelve minutes later, the organizer checks the same link and sees the textbook fund.

| Student’s browser | Organizer’s browser |
| --- | --- |
| [![Meal fund page headed Lunch between lectures](evidence/working/E05-student.png)](evidence/working/E05-student.png) | [![Textbook fund page headed Books for every desk](evidence/working/E05-organizer.png)](evidence/working/E05-organizer.png) |

**Your assignment** is to explain how both observations could be accurate. Was the wrong artwork used? Do the two QR codes contain different addresses? Did the service send the same link to different pages at different times?

This is a controlled exercise. The browser images above are simulated visits from exhibit E05. The lab used fictional campaigns, a virtual disk and a digital print render. No payments were accepted.

## Before you start

1. Download the current lab above or choose **Code → Download ZIP**. Extract it and open the folder containing this README. The nested `PaperTrailz-Lab.zip` preserves the earlier lab package. Leave it closed.
2. Make a separate case folder for your notes and exports. Save a copy of the [worksheet](investigation/PaperTrailz-Worksheet.pdf) there. Work from `evidence/working` and leave `evidence/originals` untouched.
3. Have these three tools ready. The disk image and Splunk app are supplied. You can complete the investigation with the redirect server offline.

| Tool | What you will do |
| --- | --- |
| [Autopsy for Windows](https://www.autopsy.com/download/) | Examine the disk and export the artwork. The instructions follow version 4.23.1. |
| [CyberChef](https://gchq.github.io/CyberChef/) | Check the exported file and read both QR codes. The Windows review used the hosted version. |
| [Splunk Enterprise](https://www.splunk.com/en_us/download/splunk-enterprise.html) | Open the supplied app, search the event lookup and compare client receipts. |

### Evidence checklist

| Exhibit | Working files | Question |
| --- | --- | --- |
| E01 | [E01-CampusHope.dd](evidence/working/E01-CampusHope.dd) | Which poster did the print record authorize? |
| E02 | [E02-print-render.jpg](evidence/working/E02-print-render.jpg) | What address appears on the rendered poster? |
| E03 | [Server redirects](evidence/working/E03-redirects.jsonl) | Which destination did the service return for each request? |
| E04 | [Change history](evidence/working/E04-changes.jsonl) | When did the stored destination change? |
| E05 | [Baseline](evidence/working/E05-baseline.png) · [Student](evidence/working/E05-student.png) · [Organizer](evidence/working/E05-organizer.png) | Which pages did the three browsers display? |
| E06 | [Client receipts](evidence/working/E06-client.jsonl) | What HTTP status and Location did each client receive? |

<details>
<summary>Optional integrity check before opening E01</summary>

From the extracted project folder, run the supplied read-only verifier with Python 3.

```sh
python simulation/verify_case.py
```

It checks the [custody log](documentation/custody.csv) and [file inventory](SHA256SUMS.txt). If a file fails verification, record the discrepancy and re-extract a clean copy before proceeding. The [evidence register](documentation/evidence-register.csv) lists each item's size and SHA-256.

</details>

## Part 1. Autopsy

### 1. Open the disk image

1. Select **Create New Case** and choose a case directory outside the evidence folders. If your existing case already contains E01, open it and go straight to the **Data Sources** tree.
2. For a new case, select **Add Data Source → Disk Image or VM File**. Browse to `evidence/working/E01-CampusHope.dd`. This is a 16 MiB raw disk image. The prefix `E01` is its exhibit number.
3. Choose **Asia/Amman**. Leave optional ingest modules unchecked for this file inspection and finish adding the source.
4. Expand **Data Sources**, then the host and **E01-CampusHope.dd**. Select the image. Record the volume label and the two case folders. [View 06 notes](investigation/windows/README.md#06-data-source) · [File listing](investigation/fls.txt)

<details>
<summary>See the setup screens</summary>

**New case.** Enter a case name such as `PTZ-01-Demo`. Keep the base directory outside the evidence folders and choose **Single-User**.

![Autopsy New Case Information window](investigation/screenshots/windows/Autopsy-new-case.png)

**Host.** Keep the option that generates a host name from the data source.

![Autopsy Select Host step](investigation/screenshots/windows/Autopsy-host.png)

**Type.** Choose **Disk Image or VM File**.

![Autopsy Select Data Source Type step with Disk Image or VM File selected](investigation/screenshots/windows/Autopsy-source-type.png)

**Image.** Browse to the copy in `evidence/working` and set the time zone.

![Autopsy Select Data Source step with the working E01 image and Asia/Amman](investigation/screenshots/windows/Autopsy-source-path.png)

**Ingest.** Choose **Deselect All**.

![Autopsy Configure Ingest step with the listed modules unchecked](investigation/screenshots/windows/Autopsy-ingest.png)

</details>

### 2. Identify the approved poster

1. Open **Artwork**. Select each PNG and inspect the **Application** tab. Record both filenames and sizes. Which record could confirm the intended print version?
2. Open **Records → Approval.txt → Text → Extracted Text**. Zoom in until you can read the entire SHA-256 value. Record the approved filename and all 64 hexadecimal characters in the worksheet.
3. Return to **Artwork**. Right-click the file named in the approval, choose **Extract File(s)** and save it to your separate case folder. Keep the other PNG available for comparison.

<details>
<summary>See the Autopsy screens</summary>

![Autopsy with the Artwork folder open and Approved.png selected](investigation/screenshots/windows/Autopsy-artwork.png)

![Autopsy showing the text of Approval.txt with its SHA-256 value](investigation/screenshots/windows/Autopsy-approval.png)

**Extract File(s)** opens this window. Save the PNG in the `Export` folder of your case.

![Autopsy Save window exporting Approved.png to the Export folder](investigation/screenshots/windows/Autopsy-extract.png)

![File Explorer showing Approved.png in the case Export folder](investigation/screenshots/windows/Export-folder.png)

</details>

[View 07 artwork notes](investigation/windows/README.md#07-artwork) · [View 08 approval notes](investigation/windows/README.md#08-print-approval)

**Next, open CyberChef** with the exported PNG, the reference digest and E02 ready. Hash the exported file. A screenshot of its preview has different bytes.

## Part 2. CyberChef

### 3. Verify the export

1. Start with an empty recipe. In **Input**, choose **Open file as input** and select your exported PNG.
2. Drag **SHA2** into the recipe. Set **Size** to `256` and **Rounds** to `64`. Enable **Auto Bake** or select **Bake**.
3. Compare the complete output with the value from `Approval.txt`. If they differ, check the filename, input size and recipe before continuing. Record any discrepancy.

<details>
<summary>See how to open the exported file</summary>

![CyberChef Open file as input window with Approved.png selected](investigation/screenshots/windows/CyberChef-open-file.png)

</details>

<details>
<summary>Check your work against the lab SHA2 screen</summary>

![CyberChef SHA2 settings and output for the approved artwork](investigation/screenshots/windows/CyberChef-SHA256.png)

The digest identifies the artwork within this exercise.

</details>

**PowerShell alternative.** Hash the exported file from Windows and compare the result with `Approval.txt`. Change the path to match your case folder. You still need CyberChef for the QR codes.

```powershell
(Get-FileHash -Algorithm SHA256 "F:\PTZ-01-Demo\Export\Approved.png").Hash.ToLower()
```

<details>
<summary>Check your work against the PowerShell result</summary>

![PowerShell SHA-256 output for the exported Approved.png, with the file shown in the Export folder](investigation/screenshots/windows/PowerShell-SHA256.png)

</details>

### 4. Compare the QR codes

1. Remove **SHA2** from the recipe. Keep the exported PNG as input. Add **Parse QR Code** and uncheck **Normalise image**.
2. Copy the full output as text. Load `evidence/working/E02-print-render.jpg` and record its output separately.
3. Compare the scheme, host, port and path. Copy the characters after `/r/` exactly. That identifier connects the artwork to the service logs. Leave the loopback address unopened.

| Artwork exported from E01 | E02 digital print render |
| --- | --- |
| <img src="investigation/export/Autopsy-approved.png" width="220" alt="Exported CampusHope textbook poster"> | <img src="evidence/working/E02-print-render.jpg" width="238" alt="Angled render of the same textbook poster"> |

These are the case files. Compare their **decoded text** even when their formats, sizes and appearance differ.

<details>
<summary>Compare the two CyberChef outputs</summary>

![Parse QR Code result for Approved.png](investigation/screenshots/windows/CyberChef-approved.png)

![Parse QR Code result for E02-print-render.jpg](investigation/screenshots/windows/CyberChef-render.png)

From the original lab: [Approved PNG result](investigation/screenshots/CyberChef-approved.png) · [E02 JPEG result](investigation/screenshots/CyberChef-render.png)

</details>

## Part 3. Splunk Enterprise

### 5. Open the case and confirm the lookup

1. Sign in to Splunk Web. If PaperTrailz is already installed, open it. Otherwise choose **Apps → Manage Apps → Install app from file** and select [splunk/PaperTrailz.spl](splunk/PaperTrailz.spl). Follow any restart prompt.
2. In **Apps → PaperTrailz**, open **Search**. Run the following search. Confirm there is one run and that `link_id` matches your QR result.

```spl
| inputlookup ptz_events.csv
| stats count AS rows dc(event_id) AS unique_events BY run_id link_id event_type
```

<details>
<summary>Check your work against the installed app and first search</summary>

![Splunk Manage Apps row showing PaperTrailz 1.0.0 enabled](investigation/screenshots/windows/Splunk-app.png)

![Splunk search showing 2 change events and 49 redirect events for link 7K2](investigation/screenshots/windows/Splunk-first-search.png)

</details>

The app includes [one lookup](splunk/papertrailz/lookups/ptz_events.csv) built from E03, E04 and E06. It already pairs redirects with receipts by request ID. Importing the same records again could double-count traffic. If Splunk cannot find the lookup, check that Search is open inside PaperTrailz or use the [lookup setup guide](splunk/README.md#lookup-only-route).

### 6. Reconstruct the timeline

Open **PaperTrailz | Donation link 7K2** and set **Requests to inspect** to **All requests**. Read the summary and charts, then scroll to **Configuration history** and **Request details**. Return to **Search** and run each query separately. In **Statistics**, keep all fractional seconds.

<details>
<summary>Check your work against the dashboard</summary>

![PaperTrailz dashboard totals, request timeline and destination split](investigation/screenshots/windows/Splunk-dashboard.png)

</details>

**A. Which edits changed the destination?**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="change"
| sort 0 num(epoch)
| table amman actor old_destination new_destination
```

Record both times and paths. Subtract the first timestamp from the second. Compare the result with the dashboard’s rounded interval.

<details>
<summary>Check your work against search A</summary>

![Splunk search results listing the two changes to link 7K2](investigation/screenshots/windows/Splunk-changes.png)

</details>

**B. How many distinct requests went to each page?**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect" status=302
| stats dc(request_id) AS requests BY destination
```

Switch between **Textbook fund** and **Meal fund** on the dashboard. Only the bottom detail table should change. The summary covers the full case.

<details>
<summary>Check your work against search B and the filter</summary>

![Splunk search showing 7 requests to /books and 42 to /meals](investigation/screenshots/windows/Splunk-counts.png)

![PaperTrailz dashboard filtered to Meal fund, with only /meals rows in the request table](investigation/screenshots/windows/Splunk-meal-filter.png)

</details>

**C. What did the student and organizer receive?**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect"
| search client_label="student" OR client_label="organizer"
| sort 0 num(epoch)
| table amman client_label status destination received_location request_id
```

Copy each `request_id`. Find it in both E03 and E06 using a text editor. Compare the server’s `destination` with the client’s `location` and check the corresponding E05 image. The lookup’s `amman` field gives the server event time in UTC+03:00. Raw log timestamps use UTC. The client records receipt slightly later.

<details>
<summary>Check your work against search C</summary>

![Splunk search showing the student sent to /meals and the organizer sent to /books](investigation/screenshots/windows/Splunk-student-organizer.png)

</details>

**D. Do all the receipts agree?**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect"
| eval mismatch=if(isnull(received_location) OR destination!=received_location,1,0)
| stats count AS redirects dc(request_id) AS distinct_requests sum(mismatch) AS mismatches
```

Compare the row count, distinct request count and mismatch count. Explain why an HTTP 302 response alone cannot establish that a person viewed the destination.

<details>
<summary>Check your work against search D</summary>

![Splunk search showing 49 redirects, 49 distinct requests and 0 mismatches](investigation/screenshots/windows/Splunk-receipts.png)

</details>

## Investigation worksheet

[Open the fillable PDF](investigation/PaperTrailz-Worksheet.pdf), choose **Download raw file** on GitHub and save your answers outside the evidence folders.

| Question | Support your answer with |
| --- | --- |
| 1. Which artwork did the print record select? | The E01 paths, file sizes and hash comparison |
| 2. Did the QR payload differ between the two files? | Both complete decoded URLs and the link ID |
| 3. When did the mapping change, and for how long? | The two E04 entries in chronological order |
| 4. Which requests fell inside the change interval? | The two named request IDs, timestamps, destinations and receipts |
| 5. How many distinct redirects went to each destination? | The counts from B and the consistency check from D |
| 6. What explains the two pages, and what remains unknown? | A short conclusion with at least one limitation |

<details>
<summary><strong>Check your findings after completing the worksheet</strong></summary>

The 240-byte approval record names `Approved.png` (190,699 bytes). Its SHA-256 is `9ab886cd3ba91728cc9d88783ccc10e218ad6cf976318460d9903c5ae450b77d`. The draft is 190,664 bytes and has a different digest. Both the approved PNG and E02 decode to `http://127.0.0.1:8765/r/7K2`.

| Amman time on 12 December | Recorded event |
| --- | --- |
| 15:13:39.412671 | The lab driver switched `/books` to `/meals`. |
| 15:18:59.436225 | Student request `6f8e1cdaebb1443aa126d74d56aaf716` received `/meals`. |
| 15:30:39.412858 | The mapping returned to `/books`. |
| 15:30:59.423734 | Organizer request `56faf82590a24c0fb807c92f4e1656bf` received `/books`. |

The mapping changed for **17 minutes** to the nearest second. Of 49 distinct redirects, four went to `/books` before the first edit, 42 to `/meals` during the change and three to `/books` after restoration. All 49 receipts matched. The organizer checked about 20 seconds after restoration.

The same link served different destinations at different times. The account label `campaign-admin` came from the lab driver. These records cannot identify a human operator, establish intent, count unique people or prove a payment. The rendered JPEG cannot authenticate a physical poster.

[Investigation journal](investigation/Case-notes.md) · [Calculated results](investigation/results.json) · [Offline dashboard screenshot](investigation/screenshots/Offline-dashboard.png)

</details>

## Presenter and verification notes

- **Report appendices.** [Evidence register](documentation/evidence-register.csv) · [Chain of custody](documentation/custody.csv) · [SHA-256 log](documentation/evidence-sha256.txt) · [Verification summary](documentation/Verification-summary.md) · [Event comparison](documentation/event-comparison.csv)
- **11-minute class demo.** Allow one minute for the incident, three for Autopsy, two for CyberChef, four for the Splunk timeline and one for conclusions. Use the [printable poster](assets/poster/Approved.pdf) to introduce the case.
- **Offline fallback.** Open [Dashboard.html](Dashboard.html) from the extracted folder. This separate browser dashboard includes the earlier Linux Autopsy Forensic Browser 2.24 captures. The [Windows review](investigation/windows/README.md) and [12-view register](investigation/windows/Caption-plan.csv) describe the 22 December session. Cropped [Windows screenshots](investigation/screenshots/windows/) appear in the steps above. The [capture script](investigation/windows/New-PaperTrailzCaptureSet.ps1) keeps originals separate from presentation crops.
- **Secondary check.** Compare the [exhibit hashes](documentation/evidence-sha256.txt) with the [PowerShell verification](investigation/PowerShell-verification.txt). To repeat the media check, run `pwsh -NoProfile -File simulation/verify_media.ps1`.
- **Lab preparation.** The [proposal](proposal/PaperTrailz_Solo_Proposal.pdf) described a physical USB, FTK Imager and a photograph. The [recorded exercise](documentation/Tools.md) used GNU dd on a file-backed FAT16 volume and a digital print rendering. The [reproduction guide](simulation/README.md) is for a separate run. Preserve this package.

### Credits and assistance

The student selected the project name, directed the scope and supplied the Windows review. ChatGPT assisted with the case, artwork, software, analysis, documentation and worksheet. Codex ran the simulated traffic in a Linux workspace. The [Phoenix lab](https://github.com/ameezo/phoenix) inspired the student walkthrough format. [Original planning notes](documentation/Planning.md)

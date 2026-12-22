# Project PaperTrailz

**PTZ-01 · Solo digital forensics lab · 12 December 2026**

A student opens the QR link on a textbook fundraiser poster and sees a meal fund. Twelve minutes later, the organizer checks the same link and sees the textbook fund. **How could both observations be correct?**

| Student · 15:18:59 · `/meals` | Organizer · 15:30:59 · `/books` |
| --- | --- |
| [![Student's simulated browser shows Lunch between lectures](evidence/working/E05-student.png)](evidence/working/E05-student.png) | [![Organizer's simulated browser shows Books for every desk](evidence/working/E05-organizer.png)](evidence/working/E05-organizer.png) |

The approved artwork and print render encode the same short link, `7K2`. The lab driver changed its destination for **17 minutes**. During that interval 42 requests received `/meals`. The other seven received `/books`. All 49 client receipts agree with the server logs. The two pages above are E05 captures from scripted browser visits. These counts measure simulated requests. No donations were processed.

[Download the original lab ZIP](https://github.com/magdiemad5s/project-PaperTrailz/raw/refs/heads/main/PaperTrailz-Lab.zip) · [Offline dashboard screenshot](investigation/screenshots/Offline-dashboard.png) · [Read the Windows validation record](investigation/windows/README.md) · [Planning notes](documentation/Planning.md)

## Follow the evidence

| Tool | Question | Screens and records |
| --- | --- | --- |
| **Autopsy** | Which artwork was approved? | [Disk image](investigation/screenshots/Autopsy-image.png) · [Artwork](investigation/screenshots/Autopsy-artwork.png) · [Print approval](investigation/screenshots/Autopsy-approval.png) |
| **CyberChef** | Does the export match the approval, and do both QR codes identify the same link? | [SHA-256 check](investigation/screenshots/CyberChef-SHA256.jpg) · [Approved PNG](investigation/screenshots/CyberChef-approved.png) · [Rendered JPEG](investigation/screenshots/CyberChef-render.png) |
| **Splunk Enterprise** | When did the destination change and which requests were affected? | [Windows observations](investigation/windows/README.md#what-the-previews-show) · [Four searches](splunk/README.md#screen-by-screen-checks) · [Lookup](splunk/papertrailz/lookups/ptz_events.csv) |

**Windows review · 22 December 2026.** The [12-view register](investigation/windows/Caption-plan.csv) covers both Splunk dashboard views, four searches, three Autopsy views and three hosted CyberChef views. It records observations from previews. The original PNG hashes, per-file capture times and reviewed Windows crops are pending. The linked Autopsy and CyberChef images come from the separate lab workspace. The [offline capture tool](investigation/windows/New-PaperTrailzCaptureSet.ps1) prepares the Windows originals and presentation crops in separate archives.

## Start here

- Extract the original lab ZIP and open **[Dashboard.html](Dashboard.html)** in a browser to explore the recorded run offline. Click a time bin to filter the request table, inspect an event, search a request ID, enlarge a screenshot, or download the event records.
- Install **[the Splunk app](splunk/PaperTrailz.spl)** in Splunk Enterprise using the [installation guide and searches](splunk/README.md). Its seven panels read one packaged CSV. The Windows validation used this app and lookup in Splunk Web. The offline dashboard is a separate view of the same run.
- Check the **[investigation journal](investigation/Case-notes.md)** for measured timings, counts, source IDs, and limitations. The [tools and setup notes](documentation/Tools.md) describe how the evidence was made. The [proposal](proposal/PaperTrailz_Solo_Proposal.pdf) records the earlier plan.
- Use the [printable A4 poster](assets/poster/Approved.pdf) or [approved PNG](assets/poster/Approved.png) for the live demonstration. Decode the loopback URL as text. The recorded case can be examined with the server off.

## What the exhibits contain

| Item | Evidence to inspect |
| --- | --- |
| E01 | [FAT16 raw image](evidence/working/E01-CampusHope.dd), 16 MiB, containing two posters and the simulated print approval |
| E02 | [Digital render](evidence/working/E02-print-render.jpg) used in place of a physical photograph |
| E03 | [Server redirects](evidence/working/E03-redirects.jsonl) with request and event IDs |
| E04 | [Change history](evidence/working/E04-changes.jsonl) showing the two controlled edits |
| E05 | Browser screenshots for [baseline](evidence/working/E05-baseline.png), [student](evidence/working/E05-student.png) and [organizer](evidence/working/E05-organizer.png) |
| E06 | [Client observations](evidence/working/E06-client.jsonl) of each status and Location header |

The evidence directory holds separate originals and working copies. The [register](documentation/evidence-register.csv), [custody records](documentation/custody.csv), [hash log](documentation/evidence-sha256.txt), and [file inventory](SHA256SUMS.txt) document this package. The source paths under /tmp identify temporary lab sources at acquisition. Use the included working copies for examination.

## Demonstration sequence (11 minutes)

1. **One minute** — Show the physical or digital poster. Ask why the student and organizer might have seen different pages. Explain that this run used a rendered poster and locally simulated traffic.
2. **Three minutes** — Open E01 as a disk image in Autopsy. In the Linux legacy browser select a partition, FAT16, offset zero. In Windows Autopsy use Disk Image or VM File. Inspect Records/Approval.txt and export Artwork/Approved.png. Locate the reference SHA-256 and explain why the draft was excluded. [Existing exports](investigation/export/) and [tool screenshots](investigation/screenshots/) are included.
3. **Two minutes** — In CyberChef, run SHA2 with size 256 and 64 rounds on the exported PNG. Compare the result with the approval. Clear the recipe and use Parse QR Code with Normalise image off on the PNG and E02. Carry the shared link ID `7K2` into Splunk.
4. **Four minutes** — Open the Splunk app. Locate the mapping edits and count redirects by destination. Link the two named visits to receipts by request ID. Show the screenshots. Use the standalone dashboard to cross-check.
5. **One minute** — Discuss what the logs can establish. Repeated requests may come from a single client. The demonstration shows a controlled destination change. It cannot establish criminal intent, the identity of a person, or a payment.

## Reproduce or verify

The original lab ZIP preserves the 12 December package and its own manifest. The repository includes the later Windows notes and supplementary CyberChef SHA-256 screenshot. From either project root, run `python simulation/verify_case.py` using Python 3 to check the supplied custody digests and the complete file manifest. An optional PowerShell check is available with `pwsh -NoProfile -File simulation/verify_media.ps1`. The verification scripts only read files. For a new lab run, work on a separate copy and use the [reproduction guide](simulation/README.md). Preserve the original package.

## Scope and assistance

The lab uses a file-backed FAT16 volume imaged with GNU dd and a digital print rendering. The original proposal described a physical USB drive, FTK Imager and a photograph. The Windows review examined the preserved case without rerunning the simulation. The original investigation journal records the tools available during acquisition.

ChatGPT helped develop the case, proposal, logos, software, evidence workflow, analysis, dashboard, screenshot register and documentation. Codex ran this controlled exercise in a Linux workspace. The student selected the project name, directed the scope, supplied the Windows validation results and confirmed the screenshot session’s UTC offset.

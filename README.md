# Project PaperTrailz

**PTZ-01 · Solo digital forensics lab · 12 December 2026**

At a fictional university charity fair, a student describes a meal fund page where a textbook campaign should have opened. Twelve minutes later the organizer sees the textbook fund. This exercise uses local HTTP traffic, two simulated roles, a virtual disk and a generated poster to test how the two observations can agree.

The recorded switch lasted 17 minutes. The test client received 42 redirects to the meal fund and seven to the textbook fund. All 49 client receipts matched the server logs.

[Download the complete lab ZIP](https://github.com/magdiemad5s/project-PaperTrailz/raw/refs/heads/main/PaperTrailz-Lab.zip) · [View the dashboard screenshot](investigation/screenshots/Offline-dashboard.png) · [Read the original planning notes](documentation/Planning.md)

## Start here

- Open **[Dashboard.html](Dashboard.html)** in a browser for an offline review of this capture. All data and screenshots are embedded. Click a time bin to filter the request table, inspect an event, search a request ID, enlarge a screenshot, or download the event records. The browser view works separately from Splunk.
- Install **[the Splunk app](splunk/PaperTrailz.spl)** in Splunk Enterprise using the [installation guide and searches](splunk/README.md). Its seven panels read one packaged CSV. This package has been checked locally with AppInspect. Running the searches and capturing the dashboard in Splunk Web require a Splunk instance.
- Check the **[investigation journal](investigation/Case-notes.md)** for measured timings, counts, source IDs, and limitations. The [tools and setup notes](documentation/Tools.md) describe how the evidence was made. The [proposal](proposal/PaperTrailz_Solo_Proposal.pdf) records the earlier plan.
- Use the [printable A4 poster](assets/poster/Approved.pdf) or [approved PNG](assets/poster/Approved.png) for the live demonstration. The QR points to a local-only service. The screenshots and all analysis are available with the server off.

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

1. **One minute.** Show the physical or digital poster. Ask why the student and organizer might have seen different pages. Explain that this run used a rendered poster and locally simulated traffic.
2. **Three minutes.** Open E01 as a disk image in Autopsy. In the Linux legacy browser select a partition, FAT16, offset zero. In Windows Autopsy use Disk Image or VM File. Inspect Records/Approval.txt and export Artwork/Approved.png. Compare SHA-256 with the print record and show the draft's distinct hash. [Existing exports](investigation/export/) and [tool screenshots](investigation/screenshots/) are included.
3. **Two minutes.** In CyberChef add Parse QR Code. Decode the exported PNG and E02 one at a time. Compare the full URLs. Carry the identifier from the decoded URL into the service records.
4. **Four minutes.** Open the Splunk app. Locate the mapping edits and count redirects by destination. Link the two named visits to receipts by request ID. Show the screenshots. Use the standalone dashboard to cross-check.
5. **One minute.** Discuss what the logs can establish. Repeated requests may come from a single client. The demonstration shows a controlled destination change. It cannot establish criminal intent, the identity of a person, or a payment.

## Reproduce or verify

From the extracted project root, run `python simulation/verify_case.py` using Python 3 to check the supplied custody digests and the complete file manifest. Optional PowerShell check: `pwsh -NoProfile -File simulation/verify_media.ps1`. The verification scripts only read files. For a new lab run, work on a separate copy and use the [reproduction guide](simulation/README.md). Preserve the original package.

## Scope and assistance

This delivery covers the local setup, both campaign pages, a timed simulation, evidence acquisition, investigation records and the dashboard stage. The formal report, slide deck, backup video, classroom rehearsal and submission are later tasks. The original project plan proposed FTK Imager, a physical USB and a photograph. This Linux run uses GNU dd on a file-backed volume and a digital print rendering. Record the tools used in the actual presentation and check course approval for changes.

ChatGPT helped develop the case, proposal, logos, software, evidence workflow, analysis, dashboard and documentation. Codex ran this controlled exercise in a Linux workspace. The student selected the project name and directed the scope. The student should document their own reproduction, review, conclusions and contribution in line with course policy.

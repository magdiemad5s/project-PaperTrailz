# Windows capture record

**22 December 2026 · UTC+03:00**
The 12 Windows previews cover all 11 items in the capture brief. Two overlapping views show the Splunk dashboard. The [caption plan](Caption-plan.csv) records the visible results for each view. The published [cropped screenshots](../screenshots/windows/) include setup steps captured later that evening in a separate demonstration case, `PTZ-01-Demo`. The original PNGs stay private and the full verified crop set is pending. The blank capture times and SHA-256 fields require the original autosaves.

The incident took place in a controlled simulation on **12 December 2026**. The times below come from the simulated server records in Amman time. The Splunk search time range describes the search session. Neither supplies a screenshot timestamp.

## Autopsy 4.23.1 on Windows

These steps follow the three Windows previews. The links open the disk image, listing and exported files from the case. The Windows captures of the artwork and approval steps are in the [cropped screenshots](../screenshots/windows/).

### 06 Data source

Expand **Data Sources → E01-CampusHope.dd_1 Host → E01-CampusHope.dd**. The root listing shows the volume label `CAMPUSHOPE` and the folders `Artwork` and `Records`.

[Working disk image](../../evidence/working/E01-CampusHope.dd) · [Recorded file listing](../fls.txt)

### 07 Artwork

Select **Artwork → Approved.png**. The **Application** tab shows the green *Books for every desk* poster at 22% zoom. The textbook fund label and QR code are visible. The listing gives 190,699 bytes for [Approved.png](../export/Approved.png) and 190,664 bytes for [Draft.png](../export/Draft.png).

### 08 Print approval

Select **Records → Approval.txt**, then **Text → Extracted Text**. At 250% zoom the [240-byte approval record](../export/Approval.txt) specifies “The print run uses Approved.png. Discard all draft versions.”

Compare the exported artwork with this reference SHA-256 in CyberChef.

```text
9ab886cd3ba91728cc9d88783ccc10e218ad6cf976318460d9903c5ae450b77d
```

The digest matches the [Autopsy export](../export/Autopsy-approved.png). The draft has a different digest. This check identifies the approved artwork within the exercise.

## What the previews show

| View | Check | Observation |
| --- | --- | --- |
| 09 | CyberChef SHA2 | Size 256 and 64 rounds produced the [approval digest](../export/Approval.txt) for the exported PNG. |
| 10 | Approved QR | With **Normalise image** off, Parse QR Code returned `http://127.0.0.1:8765/r/7K2`. |
| 11 | Rendered QR | The selected `E02-print-render.jpg` is 122,915 bytes. Its output matches the approved PNG. |
| 01 top | Splunk dashboard | **All requests** shows 49 redirects, 42 to `/meals` and 00:17:00 between edits. |
| 01 bottom | Dashboard detail | The two staged edits appear above the request table. Four visible `/books` rows precede the first visible `/meals` row. |
| 02 | Change history | `/books` changed to `/meals` at 15:13:39.412671. The original mapping returned at 15:30:39.412858. |
| 03 | Distinct HTTP 302 requests | 7 to `/books` and 42 to `/meals`. |
| 04 | Named requests | The student request at 15:18:59.436225 went to `/meals`. The organizer request at 15:30:59.423734 went to `/books`. Both client receipts agree. |
| 05 | Consistency | 49 simulated redirects, 49 distinct request IDs and zero missing or unequal receipt destinations. |

The Autopsy title bar shows **4.23.1**. The Windows session used the approved hosted version of CyberChef at `gchq.github.io`. Its numbered release is unknown. The local validation record reports Splunk Enterprise **10.9.0.3**. The previews do not display a Splunk version. The [original lab archive](../screenshots/) includes the older Linux Autopsy Forensic Browser 2.24 captures. Its interface differs from the Windows application above.

## Preserve the session locally

The [PowerShell script](New-PaperTrailzCaptureSet.ps1) expects all 12 full-size autosaves from the 19:42–19:50 session. For Autopsy views 06–08, the crops retain the left data source tree and the full width of the file listing. Already cropped images should be kept separately. Run it from the repository root on the capture computer with the original Snipping Tool filenames intact. The default source is the current user's Pictures folder under Screenshots. The default output directory is `F:\PaperTrailz Validation` and must already exist.

```powershell
.\investigation\windows\New-PaperTrailzCaptureSet.ps1
```

Use `-Source` and `-Validation` to select different existing directories. The script reads the time to the second from the autosave name, records the confirmed offset, and stores filesystem times separately. It checks for 12 distinct hashes and timestamps, compares the existing top-dashboard duplicate when present, and checks the layouts against the observed sequence. Review each pairing in `Review-crops.html` before sharing any crop. Layout checks alone cannot verify the meaning of a screenshot.

- **Private originals.** `PaperTrailz-Windows-Screenshots.zip` contains 12 byte-for-byte copies under their brief labels and `captions.csv`. Keep this archive private. Browser tabs, bookmarks and source file details may identify the operator.
- **Presentation copies.** `PaperTrailz-Windows-Crops.zip` contains 12 cropped PNGs and `crops.csv`. The register links each crop to the source hash, capture time and pixel coordinates. The right and bottom bounds are exclusive. The script checks every decoded pixel against the source region.
- **Verification.** The script reopens both archives, checks their contents against the registers and writes the paths and archive hashes in `Verification.txt`. If a destination ZIP already exists, a fresh subfolder holds both new ZIPs. The script has no publishing step.

The artwork digest, screenshot hashes and cropped file hashes refer to different files. Use [the Splunk searches](../../splunk/README.md#screen-by-screen-checks) to compare the displayed results with the packaged lookup.

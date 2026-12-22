# Windows capture record

**22 December 2026 · UTC+03:00**
The 12 Windows previews cover all 11 items in the capture brief. Two overlapping views show the Splunk dashboard. The [caption plan](Caption-plan.csv) records the visible results for each view. The original PNGs and verified crops are pending. The blank capture times and SHA-256 fields require the original autosaves.

The incident took place in a controlled simulation on **12 December 2026**. The times below come from the simulated server records in Amman time. The Splunk search time range describes the search session. Neither supplies a screenshot timestamp.

## What the previews show

| View | Check | Observation |
| --- | --- | --- |
| 06 | Autopsy data source | The root of `E01-CampusHope.dd` contains `Artwork` and `Records`. |
| 07 | Artwork | The selected `Approved.png` is 190,699 bytes. The listing also contains `Draft.png`. The preview shows a textbook fund poster. |
| 08 | Print approval | `Records/Approval.txt` identifies `Approved.png`, excludes drafts and gives a reference digest. |
| 09 | CyberChef SHA2 | Size 256 and 64 rounds produced the [approval digest](../export/Approval.txt) for the exported PNG. |
| 10 | Approved QR | With **Normalise image** off, Parse QR Code returned `http://127.0.0.1:8765/r/7K2`. |
| 11 | Rendered QR | The selected `E02-print-render.jpg` is 122,915 bytes. Its output matches the approved PNG. |
| 01 top | Splunk dashboard | **All requests** shows 49 redirects, 42 to `/meals` and 00:17:00 between edits. |
| 01 bottom | Dashboard detail | The two staged edits appear above the request table. Four visible `/books` rows precede the first visible `/meals` row. |
| 02 | Change history | `/books` changed to `/meals` at 15:13:39.412671. The original mapping returned at 15:30:39.412858. |
| 03 | Distinct HTTP 302 requests | 7 to `/books` and 42 to `/meals`. |
| 04 | Named requests | The student request at 15:18:59.436225 went to `/meals`. The organizer request at 15:30:59.423734 went to `/books`. Both client receipts agree. |
| 05 | Consistency | 49 simulated redirects, 49 distinct request IDs and zero missing or unequal receipt destinations. |

The Autopsy title bar shows **4.23.1**. The Windows session used the approved hosted version of CyberChef at `gchq.github.io`. Its numbered release is unknown. The local validation record reports Splunk Enterprise **10.9.0.3**. The previews do not display a Splunk version. The [original lab screenshots](../screenshots/) document a separate session.

## Preserve the session locally

The [PowerShell script](New-PaperTrailzCaptureSet.ps1) is specific to these layouts, the confirmed session offset and the 19:42–19:50 window. Run it from the repository root on the capture computer with the original Snipping Tool filenames intact. The default source is the current user's Pictures folder under Screenshots. The default output directory is `F:\PaperTrailz Validation` and must already exist.

```powershell
.\investigation\windows\New-PaperTrailzCaptureSet.ps1
```

Use `-Source` and `-Validation` to select different existing directories. The script reads the time to the second from the autosave name, records the confirmed offset, and stores filesystem times separately. It checks for 12 distinct hashes and timestamps, compares the existing top-dashboard duplicate when present, and checks the layouts against the observed sequence. Review each pairing in `Review-crops.html` before sharing any crop. Layout checks alone cannot verify the meaning of a screenshot.

- **Private originals.** `PaperTrailz-Windows-Screenshots.zip` contains 12 byte-for-byte copies under their brief labels and `captions.csv`. Keep this archive private. Browser tabs, bookmarks and source file details may identify the operator.
- **Presentation copies.** `PaperTrailz-Windows-Crops.zip` contains 12 cropped PNGs and `crops.csv`. The register links each crop to the source hash, capture time and pixel coordinates. The right and bottom bounds are exclusive. The script checks every decoded pixel against the source region.
- **Verification.** The script reopens both archives, checks their contents against the registers and writes the paths and archive hashes in `Verification.txt`. If a destination ZIP already exists, a fresh subfolder holds both new ZIPs. The script has no publishing step.

The artwork digest, screenshot hashes and cropped file hashes refer to different files. Use [the Splunk searches](../../splunk/README.md#screen-by-screen-checks) to compare the displayed results with the packaged lookup.

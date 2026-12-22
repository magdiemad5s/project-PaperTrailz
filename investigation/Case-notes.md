# PTZ-01 · Investigation journal

**12 December 2026 · Amman (UTC+03:00)** · Run `ptz-376715307c64`. The captured service changed its destination from the textbook fund to the meal fund for **1020.000187 seconds**. **42 of 49 requests** received the alternate path. The browser labeled student reached the meal fund. The organizer reached the textbook fund 719.983 seconds later. All traffic came from a scripted lab driver.

## What was measured

| Time in Amman | Browser check | HTTP Location | Request ID |
| --- | --- | --- | --- |
| 15:13:30.201747 | baseline | `/books` | `fecf0591bb3d4cd1a9a3289bde79f9e1` |
| 15:18:59.436225 | student | `/meals` | `6f8e1cdaebb1443aa126d74d56aaf716` |
| 15:30:59.423734 | organizer | `/books` | `56faf82590a24c0fb807c92f4e1656bf` |

- E04, first edit at 2026-12-12 15:13:39.412671, `7e4e9f5a172a4186b59abffbc3956227`. Mapping `/books` to `/meals`.
- E04, restoration at 2026-12-12 15:30:39.412858, `048ee3c92fee43ebbbaca42a29ae0129`. Mapping `/meals` to `/books`.
- E03 contains 4 redirects before the first edit, 42 in the half-open interval from the first edit to restoration, and 3 after restoration. All 49 IDs, status codes and destinations agree with E06. Additional HTTP probes inspected the 302 directly. Only the three browser checks followed it to capture the page.
- E05 contains the three browser screenshots, each linked to its E06 record by the filename label. The two named roles represent Playwright browser visits. No person, device identity, intent or payment can be inferred. The account field `campaign-admin` is assigned by the driver. It is not an authentication record.

The last pre-change response and the first edit occurred in the same second. The server issued /books at 15:13:39.410845 and recorded the change at 15:13:39.412671, a gap of 1.826 milliseconds. Keep fractional seconds when sorting the records.

## Evidence reconstruction

1. The lab driver started at 15:13:29. It exercised a fixed local short URL while the separate media exhibits were being prepared. The server logs preserve UTC with offset and microseconds. The 17 minutes and 12 minutes were target intervals. The results above use event timestamps. Server editing was driven by a monotonic clock.
2. The FAT16 training volume was made from two generated PNGs and a print approval prepared for this exercise. The file-backed volume was imaged with GNU dd into E01 at 2026-12-12T15:16:23.862474+03:00. The approval and the artwork share a generator. The hash comparison demonstrates identification against this known reference. It cannot independently authenticate a real print approval.
3. The Sleuth Kit fls listed entries 518, 520 and 582. icat exported each from a verified copy. Autopsy Forensic Browser 2.24 opened the same image as a FAT16 partition at offset 0, using the UTC time zone, a symbolic link to the working copy, and a separate case locker. Its results and approval are in [Autopsy activity logs](autopsy-logs/Lab.log) and [screenshots](screenshots). Autopsy's legacy browser also reported a parser warning for the virtual orphan-files list at the root. The named artifacts were accessible. The Autopsy and icat exports of Approved.png both match the print approval. PowerShell recorded SHA-256 `9ab886cd3ba91728cc9d88783ccc10e218ad6cf976318460d9903c5ae450b77d`. The draft differs.
4. CyberChef v11.7.0 ran locally with **Parse QR Code**, Normalise image off. Both [approved PNG](screenshots/CyberChef-approved.png) and [rendered poster](screenshots/CyberChef-render.png) decoded to `http://127.0.0.1:8765/r/7K2`. ZXing-C++ provided a second decoder check. E02 is a synthetic perspective rendering of that artwork. A real camera photo would be necessary to test an independently collected poster.
5. The analysis used the ID `7K2` from the decoded URL, checked the two edits, matched response IDs to client observations, and verified both paths across all three periods. The browser checks, printed design and server events were created as separate parts of the exercise. The browser driver requested the same URL directly. It did not simulate a human scanning a printed poster.
6. After the service stopped, the log exports and screen captures were preserved, hashed, copied and checked. The [custody log](../documentation/custody.csv) records UTC, and the [register](../documentation/evidence-register.csv) gives Amman time. Input files and the two integrity checks are retained. An independent analysis script produced a CSV for the Splunk dashboard and a standalone offline view.

## Splunk verification boundary

The locally installed Splunk AppInspect CLI checked the packaged application. Summary: 93 successful, 0 failures, 0 errors, 0 warnings. See [local results](../splunk/AppInspect.txt). The standalone view and counts use the recorded source data and Python. No live Splunk Enterprise installation was available in the original Linux lab.

**Update, 22 December 2026.** The app was installed in Splunk Enterprise 10.9.0.3 on the Windows presentation computer. The dashboard counts and filter matched the recorded results. See the [verification summary](../documentation/Verification-summary.md).

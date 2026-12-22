# Verification summary

**22 December 2026** · Supports the [forensic report](../report/PaperTrailz-Report.pdf)

## Checked from the files in this repository

| Check | Result |
| --- | --- |
| Original and working evidence files against the [custody log](custody.csv) | 16 of 16 SHA-256 values match |
| Server redirects (E03) against client receipts (E06), by request ID | 49 of 49 match |
| Splunk lookup rows against E03, E04 and E06 | 51 of 51 match |
| Destinations returned | 42 to `/meals`, 7 to `/books` |
| Time between the two edits | 1020.000187 seconds |
| Organizer check after restoration | 20.010876 seconds |

The [event comparison](event-comparison.csv) lists every event with its source line. Run `python simulation/verify_case.py` to repeat the hash checks.

## Reported from the Windows session

These results come from the local validation record. They were observed in the applications and cannot be recalculated from this repository.

| Tool | Result |
| --- | --- |
| Splunk Enterprise 10.9.0.3 | The app installed. The dashboard showed 49 redirects, 42 to `/meals` and 00:17:00 between edits. The destination filter worked. |
| Autopsy 4.23.1 | E01 opened. Both artwork files and the approval record were visible, and `Approved.png` was exported. |
| CyberChef, hosted version | The exported PNG matched the approval digest. Both images decoded to `http://127.0.0.1:8765/r/7K2`. |

No new simulation was run for these checks.

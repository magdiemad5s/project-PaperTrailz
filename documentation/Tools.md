# Environment and exhibit preparation

Linux x86-64, Debian 13, Python 3.12.14. The simulation listened on loopback port 8765 only. The endpoint returned HTTP 302 with a relative Location, a unique X-Request-ID and Cache-Control: no-store. The controller switched between two fixed local paths. It recorded a separate edit event and issued requests from both a Python HTTP client and Chromium. The browser captured each landing page after following its redirect. The service never accepted payments or personal details.

| Role | Actual tool and settings |
| --- | --- |
| Local server and artwork | Flask, Werkzeug, qrcode, Pillow, ReportLab and PyMuPDF. See the pinned Python package versions in simulation/requirements.txt. |
| Digital print exhibit and screenshots | Chromium 156.0.8078.79 and Playwright. E02 is a rendered JPEG at 1070 × 1400 with CSS rotation and perspective. E05 contains three full-page browser screenshots. |
| Virtual media | dosfstools 4.2 and mtools 4.0.48. FAT16 volume with no partition table, offset 0, 16 MiB. Tested with The Sleuth Kit 4.12.1 and Autopsy Forensic Browser 2.24 for Linux. User-local Autopsy used paths to the extracted Debian packages and a private case locker. Windows Autopsy 4 has a different interface. |
| Acquisition and verification | GNU dd with 1 MiB blocks, exclusive creation and fsync. SHA-256 at acquisition and transfer through Python hashlib. PowerShell 7.7.1 Get-FileHash for secondary verification. See custody.csv. |
| QR analysis | GCHQ CyberChef 11.7.0, Parse QR Code, Normalise image off. ZXing-C++ for a second decoding check. |
| Events and dashboard | Python verification and CSV, local standalone HTML dashboard, Classic Simple XML 1.1 Splunk package, Splunk AppInspect 4.4.1 CLI. |

## Differences from the proposal

The file-backed FAT16 image is the digital substitute for the USB. GNU dd took the acquisition role proposed for Windows FTK Imager. Autopsy and CyberChef ran on real files. The E02 digital rendering lets the QR exercise run without a physical printer. It provides no independent proof of what was on a real poster. This is a controlled technical demonstration.

For the original physical variant, use a dedicated training USB with the approved artwork, draft and print record. Select its exact model and capacity in FTK Imager, acquire to a different drive and verify. Photograph the printed QR on a camera, remove any unrelated personal details from the scene, and preserve the acquired files in a separate run. Analyze verified copies with the installed tools. Document acquisition method, clock, settings and differences. A camera can decode the loopback URL, but opening it on a phone points to the phone's own network stack. Open the decoded URL on the computer running the local service. Never overwrite the supplied exhibits.

## Official references

- [Autopsy and The Sleuth Kit](https://www.sleuthkit.org/autopsy/) · [Autopsy 4 data sources](https://sleuthkit.org/autopsy/docs/user-docs/4.23.0/ds_page.html)
- [GNU dd](https://www.gnu.org/software/coreutils/manual/html_node/dd-invocation.html) · [Get-FileHash](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/get-filehash)
- [CyberChef releases](https://github.com/gchq/CyberChef/releases) · [Parse QR Code](https://github.com/gchq/CyberChef/blob/master/src/core/operations/ParseQRCode.mjs)
- [Splunk documentation](https://help.splunk.com/) · [Splunk AppInspect](https://pypi.org/project/splunk-appinspect/)
- [Dorset Council's QR sticker case](https://www.dorsetcouncil.gov.uk/news/public-warning-scam-qr-code-stickers-found-on-parking-machines) · [Bitly on QR destination changes](https://support.bitly.com/hc/en-us/articles/7995084842765-How-do-I-redirect-a-Bitly-Code)

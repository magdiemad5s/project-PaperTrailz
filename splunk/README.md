# Open PaperTrailz in Splunk Enterprise

1. In Splunk Web, select **Apps → Manage Apps → Install app from file** using an administrator account with permission to install local apps. Upload **PaperTrailz.spl**. Follow any restart prompt. On a system administered by someone else, ask them to install the application or use the lookup-only route below.
2. Open **Apps → PaperTrailz → PaperTrailz | Donation link 7K2**. If your version opens Search, select the view from the navigation bar. The page uses Classic Simple XML 1.1 and one local, bundled CSV. It needs no custom index, script, app token, or external network service.
3. Check the totals against `investigation/results.json`. Read the two configuration events in order. Filter the detail table to the meal fund. Follow the student request ID into E03 and E06, then compare it with the organizer's response. The filter affects only the bottom table. The chart labels show Amman minutes with traffic. The elapsed time tile rounds to the nearest second.
4. Save a screenshot of the actual Splunk screen with the tool version and query settings for the presentation. This handoff includes the application package, a local AppInspect check and an independently calculated offline reproduction. Live Splunk rendering and SPL execution still need a Splunk installation.

### Lookup-only route

Upload `papertrailz/lookups/ptz_events.csv` using **Settings → Lookups → Lookup table files → New**. Save it under the exact filename `ptz_events.csv` in the same app where you create the dashboard. Choose a **Classic** dashboard and replace its source XML with `papertrailz/default/data/ui/views/case_review.xml`. Use only one copy of the lookup. The main package already includes it.

### Live searches

Use the same Splunk app context as the lookup. The lookup is a derived analysis table joining E03 with E06 by request ID and including E04 change events. It contains timestamps in UTC, Unix seconds and Amman time. Verify that the link ID matches the QR evidence and that the lookup contains exactly one run.

```spl
| inputlookup ptz_events.csv
| stats count AS rows dc(event_id) AS unique_events BY run_id link_id event_type
```

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="change"
| sort 0 num(epoch)
| table amman actor old_destination new_destination event_id
```

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect"
| stats count AS rows dc(request_id) AS requests BY destination
```

```spl
| inputlookup ptz_events.csv
| search event_type="redirect"
| where isnull(received_location) OR destination!=received_location
| table event_id request_id destination received_location
```

The final check should yield no rows on the delivered case. For a separate fresh import, extract fields from the original JSON Lines files, one JSON object per event. E03 and E04 store server events, and E06 stores independent client receipts. Counting client rows together with server redirects would double count traffic. The supplied dashboard reads only its lookup.

# Open PaperTrailz in Splunk Enterprise

1. In Splunk Web, select **Apps → Manage Apps → Install app from file** using an administrator account with permission to install local apps. Upload **PaperTrailz.spl**. Follow any restart prompt. On a system administered by someone else, ask them to install the application or use the lookup-only route below.
2. Open **Apps → PaperTrailz → PaperTrailz | Donation link 7K2**. If your version opens Search, select the view from the navigation bar. The page uses Classic Simple XML 1.1 and one local, bundled CSV. It needs no custom index, script, app token, or external network service.
3. Check the totals against `investigation/results.json`. Read the two configuration events in order. Filter the detail table to the meal fund. Follow the student request ID into E03 and E06, then compare it with the organizer's response. The filter affects only the bottom table. The chart labels show Amman minutes with traffic. The elapsed time tile rounds to the nearest second.
4. Compare the displayed results with the [Windows capture record](../investigation/windows/README.md). The 22 December review used Splunk Enterprise on the presentation computer. The earlier AppInspect report covers package checks only.

### Lookup-only route

Upload `papertrailz/lookups/ptz_events.csv` using **Settings → Lookups → Lookup table files → New**. Save it under the exact filename `ptz_events.csv` in the same app where you create the dashboard. Choose a **Classic** dashboard and replace its source XML with `papertrailz/default/data/ui/views/case_review.xml`. Use only one copy of the lookup. The main package already includes it.

### Check the run

Use the same Splunk app context as the lookup. The lookup is a derived analysis table joining E03 with E06 by request ID and including E04 change events. It contains timestamps in UTC, Unix seconds and Amman time. Verify that the link ID matches the QR evidence and that the lookup contains exactly one run.

```spl
| inputlookup ptz_events.csv
| stats count AS rows dc(event_id) AS unique_events BY run_id link_id event_type
```

The recorded run contains 49 redirect events and two change events for link `7K2`.

### Screen-by-screen checks

View 01 uses two overlapping dashboard captures. With **All requests** selected, the top shows 49 redirects, 42 to `/meals` and 00:17:00 between edits. The lower view shows the configuration history and the beginning of the receipt table. The following searches correspond to views 02–05.

**02 · Change history**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="change"
| sort 0 num(epoch)
| table amman actor old_destination new_destination
```

On 12 December 2026, the destination switched from `/books` to `/meals` at 15:13:39.412671 Amman time and switched back at 15:30:39.412858. The lab driver assigned the `campaign-admin` label.

**03 · Destinations**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect" status=302
| stats dc(request_id) AS requests BY destination
```

The two rows show seven distinct requests to `/books` and 42 to `/meals`.

**04 · Student and organizer receipts**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect"
| search client_label="student" OR client_label="organizer"
| sort 0 num(epoch)
| table amman client_label status destination received_location request_id
```

The student request went to `/meals` and the organizer request to `/books`. Use each request ID to locate its [server record](../evidence/working/E03-redirects.jsonl) and [client receipt](../evidence/working/E06-client.jsonl). The `amman` field gives the server event time. The client recorded receipt shortly afterward.

**05 · Receipt consistency**

```spl
| inputlookup ptz_events.csv
| search link_id="7K2" event_type="redirect"
| eval mismatch=if(isnull(received_location) OR destination!=received_location,1,0)
| stats count AS redirects dc(request_id) AS distinct_requests sum(mismatch) AS mismatches
```

The preserved lookup gives 49 redirects, 49 distinct requests and zero mismatches. Client receipts describe the same requests as the server rows. Adding their counts would double the traffic total.

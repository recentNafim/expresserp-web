# Web-only Factory Dashboard

The Factory Dashboard now uses the existing OPM-C-1 Batch Status endpoint:
GET {selected company base URL}/ords/rpro/batch/batch_status?p_organization_id=274

Only the organization parameter is sent, as in the supplied OPM-C-1 source.
The returned batches list provides batch_id, organization_id, batch_status,
actual_cmplt_date and plan_start_date. Status codes follow the source:
1 Pending, 2 WIP, 3 Completed, 4 Closed, -1 Cancelled, others Other.
Counts are derived from returned unique records (the source page's fallback
summary logic). They are an organization snapshot, not historical counts.
Client-side date range filters the charts only. Actual completion uses the
recorded actual_cmplt_date, including closed batches with recorded completion.
Current pending is grouped by plan_start_date, not historical backlog.
The last seven-day chart ends at the selected end date within the range.
Missing/unrecognized dates are reported; chart values count recorded dates only.
Verify API returns the complete list, and confirm date formats against real JSON.
QC and Store APIs are separate, not yet connected; unavailable is not zero.
Demo preview remains explicitly labeled and never a fallback for live data.
The obsolete factory_dashboard endpoint is no longer called.
Existing logged-in user organization list and session checks remain in place.
Server-side organization authorization must still be enforced by ORDS.
No changes to mobile/tablet, existing OPM-C-1, navigation or dependencies.

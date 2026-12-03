# Web-only Factory Dashboard

Menu: existing main dashboard > three-dot menu > Notifications > Factory Dashboard.
Only registered in GoRouter and displayed in the popup menu when kIsWeb is true.
No native UI changes or new dependencies. Uses existing Syncfusion charts.
Demo Preview is explicitly labeled and never used as a fallback for unavailable live data.

## Required ORDS endpoint (proposed, not yet deployed or verified)
GET {selected company HTTPS base URL}/ords/rpro/opm/batch/factory_dashboard
Query parameters: p_user_id, p_organization_id, p_from_date, p_to_date (YYYY-MM-DD, inclusive).
Existing DataRepo.getUserOrg supplies the permitted factory choices. Server must independently
authenticate the caller and authorize dashboard access and the requested organization; never
trust a supplied user ID as proof of identity. Use the same approved ERP authorization model.
Do not expose the data to unauthenticated callers. Do not enable permissive CORS for credentials.

Response example (illustrative only):
```json
{
  "status_code": 200,
  "organization_id": 274,
  "from_date": "2026-11-04",
  "to_date": "2026-12-03",
  "summary": {
    "total_batch": 1248, "completed_batch": 870, "pending_batch": 258,
    "wip_batch": 96, "closed_batch": 24, "qc_passed_batch": 812,
    "qc_failed_batch": 136, "qc_pending_batch": 300
  },
  "production_trend": [{"date":"2026-12-03","completed":34,"pending":14}],
  "batch_completion": [{"date":"2026-12-03","completed":42,"pending":0}],
  "store_summary": [{"subinventory_code":"G01.RM","on_hand_qty":1245780,"uom":"KG"}]
}
```
Batch status counts are mutually exclusive. QC counts should count distinct batches,
not samples; count untested/recheck separately as pending. Production trend should
use agreed daily metrics, batch_completion the last seven dates ending on to_date
within the requested range. Store is current on-hand, grouped by subinventory AND UOM;
never add mixed units. No fabricated zeros on HTTP failure or mismatched scope.
The old user-level batch summary API is deliberately not used as factory-level data.
Client expects response scope to match selection; stale responses discarded.
Before production: verify server authorization, date semantics, data definitions,
CORS, Flutter build, mobile/tablet regression and web charts. No server access available.

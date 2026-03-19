# Backend contracts used in Batch 1

The dashboard in Batch 1 is intentionally built around the backend already visible in the uploaded codebase.

## Endpoints used

### `GET /scans`
Query params:
- `org_id`
- `user_id`

Returns an array of scan summaries.

Expected shape:

```json
[
  {
    "id": "scan_123",
    "agent_name": "Support triage agent",
    "status": "completed",
    "risk_score": 82,
    "risk_level": "low",
    "recommendations": "...",
    "created_at": "2026-03-18T21:01:00",
    "completed_at": "2026-03-18T21:04:00"
  }
]
```

### `GET /stats`
Query params:
- `org_id`
- `user_id`

Expected shape:

```json
{
  "total_scans": 12,
  "completed_scans": 10,
  "avg_risk_score": 76.4,
  "risk_breakdown": {
    "critical": 1,
    "high": 2,
    "medium": 5,
    "low": 4
  }
}
```

### `DELETE /scans/{id}`
Deletes a scan row from the dashboard.

## Contract assumptions

- If `org_id` exists, it is preferred over `user_id`
- Dates may arrive without a trailing `Z`, so the frontend normalizes them before rendering relative time
- Risk level may be absent, so some UI states fall back to score-based thresholds

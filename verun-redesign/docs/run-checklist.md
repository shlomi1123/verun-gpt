# Run checklist

## Before running
- rotate any previously exposed Clerk secret keys
- create a fresh `.env.local` from `.env.example`
- verify your API base URL

## Install and run

```bash
npm install
npm run dev
```

## Validate
- sign in with Clerk
- open `/dashboard`
- verify scans load from `/scans`
- verify stats load from `/stats`
- open a scan row
- delete a scan and confirm the row disappears

## Deploy later
- add production Clerk keys
- update public app URL
- point frontend to production API base URL

# Marketing Task Manager

React + Vite + Supabase. Content calendar, events, programs/campaigns/tasks, team roles.

## Setup
1. Supabase: new project -> SQL Editor -> run `supabase/schema.sql`.
2. Authentication -> Sign In / Providers -> Email: turn **Confirm email OFF**.
3. Project Settings -> API: copy the Project URL and anon public key.
4. Push this folder to your own GitHub repo (do not commit `.env`).
5. Vercel -> Add New Project -> import repo. Add env vars `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`. Deploy.
6. Supabase -> Authentication -> URL Configuration: set Site URL to your Vercel URL.
7. Open the site, sign up, then run in SQL Editor: `update members set role='Admin' where email='you@example.com';`
8. Optional demo data: run `supabase/seed.sql`.

Local dev: copy `.env.example` to `.env`, fill in, `npm install && npm run dev`.
Free Supabase projects pause after ~7 days idle; click Restore before showing it off.

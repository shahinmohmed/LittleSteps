# LittleSteps — Baby Growth & Care Tracker

A mobile-first Next.js and Supabase starter for two parents to keep baby care records together. It includes account sign-in, family creation, a one-time invitation flow, baby profiles, daily activity entry, growth/feeding/diaper/sleep/health/purchase history, CSV export, a private photo bucket policy, and a responsive installable web app shell.

## What is ready in this build

- Supabase email/password sign-up, sign-in, sign-out, and password reset.
- Google sign-in through Supabase OAuth (requires enabling Google in Supabase Auth).
- Family setup and invitation links that are hashed in the database, single-use, and expire after seven days.
- Shared family team cards showing each invited parent's name, role, and email; each parent can edit only their own details.
- Baby profile creation and editing; date-based age display.
- Family-scoped PostgreSQL row-level security and private Storage policies.
- Create, edit, and delete for growth, feeding, diaper, sleep, purchase, health note, milestone, and diary text records.
- Dashboard summaries for daily feeds, breastfeeding duration, bottle volume, diaper counts, sleep, purchases, latest measurements, and recent activity.
- Parent-entered vaccination tracking and doctor appointment management, with the next scheduled visit and dose surfaced on Overview.
- CSV export for currently visible module data.
- PWA manifest, app icon, and a service worker that caches only the public icon (never authenticated pages or family records).

## Requirements

- Node.js 20 or newer with npm.
- A free Supabase project.

## Local setup

1. In Windows PowerShell, install dependencies: `npm.cmd install` (`npm.cmd` avoids a stale global PowerShell shim when plain `npm` is unavailable). On macOS/Linux, use `npm install`.
2. Copy `.env.example` to `.env.local` and fill in the Supabase **Project URL** and **publishable key** (`sb_publishable_...`) from the Connect dialog or Settings → API Keys.
3. In Supabase → SQL Editor, run `supabase/migrations/202611160001_initial_schema.sql`, then `supabase/migrations/202611280002_family_parent_profiles.sql`.
4. In Supabase → Authentication → URL Configuration, add your local app URL `http://localhost:3000` to the allowed redirect URLs. Configure email confirmation to your preference.
5. Start the app with `npm.cmd run dev` in Windows PowerShell (`npm run dev` on macOS/Linux) and open `http://localhost:3000`.

For the second parent, create an invitation in Settings, copy the private link, and send it directly to them. They sign up or sign in using that link. Invitation acceptance is performed by the database RPC after authentication.

### Enable Google sign-in

1. In Google Cloud Console, create an OAuth client with application type **Web application**. Add your local and production app origins as authorized JavaScript origins.
2. In Supabase → Authentication → Providers → Google, enable Google and enter the OAuth client ID and client secret. Copy the Supabase callback URL shown on that page into the Google OAuth client's **Authorized redirect URIs**.
3. In Supabase → Authentication → URL Configuration, allow `http://localhost:3000` and your production app URL as redirect URLs. Never put the Google client secret in `.env.local`, Vercel environment variables, or frontend code; keep it in Supabase's Google provider settings.

See the [Supabase Google sign-in guide](https://supabase.com/docs/guides/auth/social-sign-in/auth-google) for the current Google Console screens and callback URL details.

## Data safety

The browser uses only the Supabase publishable key (`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`). This app does not need a secret key. Never put `SUPABASE_SECRET_KEY` in a `NEXT_PUBLIC_` variable or browser code. Database records are protected by RLS functions that check family membership through the baby or family relationship. Storage is private and expects objects under `<baby UUID>/<opaque filename>`. Do not put names, email addresses, or medical details in object names. Use signed URLs for viewing private photos.

Times are stored as `timestamptz` (UTC) and rendered in the device's local timezone. The family table has a timezone preference for future timezone-aware reports. Infant growth references are not medical diagnoses; discuss questions with a pediatrician. Medicine entries are for parent-entered professional instructions only.

## Deploy to Vercel

1. Push this project to a Git provider and import it in Vercel.
2. Add `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` in the Vercel project environment settings.
3. In Supabase Auth URL Configuration, add the Vercel production URL and any preview URLs you use.
4. Deploy. No paid Vercel or Supabase plan is required for the basic app; check current service limits for your expected use.

## Current scope and next work

This is an initial functional release, not a finished clinical or data-management system. It intentionally does not claim completion of every requested feature. The database includes vaccination, appointments, medicine, inventory, product, shopping-list, and reminder tables, but their full management screens and reminder delivery are not implemented yet. Upload forms/photo timeline, WHO percentile overlays, complete family-wide backup/deletion, cross-midnight sleep edit polish, persistent pause/resume timers, broad report aggregation/PDF, and browser notification scheduling remain follow-on work. No background notification delivery is promised. The app currently displays raw recorded growth measurements and does not calculate WHO percentiles. Date range selectors on reports are presentation controls only at this stage.

No demo baby data is seeded. Run the following before production use: registration and co-parent invitation, CRUD and refresh persistence, RLS checks with a second unrelated account, timezone and overnight sleep checks, Storage policy checks, mobile and desktop visual checks, and export review. SQL migration application must be verified in the target Supabase project.

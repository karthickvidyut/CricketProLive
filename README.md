# CricketPro Live – Supabase integration baseline

## What changed
- Normalized Flutter source path to `lib/main.dart` and workflow path to `.github/workflows/android.yml` (GitHub Actions is case-sensitive).
- Added optional Supabase initialization using compile-time defines.
- Added cloud email sign-up and sign-in/profile sync in Player Registration.
- Kept local SQLite registration and scoring available; cloud profile sync requires an authenticated Supabase session.
- Added `supabase_flutter` dependency.

## Configure GitHub Actions secrets
In GitHub repository Settings → Secrets and variables → Actions, create:
- `SUPABASE_URL` = `https://tjnountlnaaxjdhufexm.supabase.co`
- `SUPABASE_PUBLISHABLE_KEY` = the `sb_publishable_...` key from Supabase API Keys.

Do not add a service-role/secret key. Do not commit credentials into source.

## Email confirmation
With Supabase email confirmation enabled, sign-up may return no active session until the player confirms their email. The player then enters the same email/password and taps **Already registered? Sign in & sync** to sync their local profile into `public.profiles`.

## Current integration boundary
This update connects authentication and permanent player profile metadata. It does not yet implement cloud events/votes, realtime ball-event replication, camera pairing, DRS clip transfer, or scheduled deletion. Player photo upload is still local until the private `player-media` bucket and its RLS policies are configured.

## Build
GitHub Actions generates the Android platform project and builds the release APK. The source has not been compiled in this environment; validate with the workflow after adding the two repository secrets.

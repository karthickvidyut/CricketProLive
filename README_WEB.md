# CricketPro Live

## Web foundation

A separate Flutter web entry point is available at `lib/main_web.dart`. It keeps the existing mobile entry point (`lib/main.dart`) intact and provides a responsive web shell, Supabase email sign-in/sign-up, and permanent player-profile read/write.

### Web build

The repository's **Web build** GitHub Actions workflow builds the web entry point and uploads `build/web/` as an artifact. Configure these repository Actions secrets first:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Then open **Actions → Web build → Run workflow**. Download the `cricketpro-live-web` artifact after the run succeeds. To deploy publicly, publish the contents of `build/web/` to a static host that supports SPA fallback.

### Current web scope

The web entry point currently includes responsive navigation, overview, account authentication, and profile editing against `public.profiles`. Match scoring, team/event workflows, camera recording, DRS, and offline local-network sync are not yet implemented in the web entry point. The existing mobile app remains unchanged by this web foundation. A successful GitHub Actions build is still required before calling the web build verified.

# CricketPro Live – Local-first upgrade

## Included in this source update
- Local player registration: first name, last name and email required; phone, preferred ground and photo optional.
- Player photos selected from the phone gallery.
- Live dashboard clock.
- ZIP-based US weather lookup and seven-day forecast using Open-Meteo (internet required; no API key).
- Video replay playback speed controls: 0.25x, 0.5x, 0.75x and 1x, plus scrubbing.
- Existing local team management, scoring, over tracker, batsman runs/balls faced, commentary, camera recording and match history.

## Not yet connected
- Email verification, event links/voting, cloud sync, public spectator access and remote photo storage require Supabase/API configuration.
- Weather currently uses ZIP lookup, not a saved ground GPS registry.
- Slow motion changes playback speed; it cannot recover frames not recorded.

## Build
Run `flutter pub get`, `flutter analyze lib`, then `flutter build apk --release`.
This source has not been compiled in this packaging environment. Validate with GitHub Actions before installing.

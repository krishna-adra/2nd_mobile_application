# Releasing

See `docs/2ndCareers_Release_Pipeline_Guide.pdf` for the full design.

## Android (works once the Play secrets exist)
0. Before a release: run `flutter pub outdated` and update packages locally (`flutter pub upgrade`, test, commit). Major bumps need a manual check. Look at the action versions in `.github/workflows/pipeline.yml` a couple of times a year.
1. Make sure `main` is green (Pipeline workflow).
2. `git tag v1.2.0 && git push origin v1.2.0` (or run **Pipeline** manually with `release_android` ticked).
3. The AAB is built, signed with the upload key, and uploaded to Play **internal** testing (status `draft` until the app has had a first manual release; switch the dispatch input to `completed` afterwards).
4. Promote to production in Play Console (staged rollout 10% -> 50% -> 100%).

Version name = tag, build number = GitHub run number. AAB, `mapping.txt` and Dart symbols are kept as artifacts for 30 days.

## Required GitHub secrets (Environment `staging`)
`ENV_FILE`, `DART_DEFINES_JSON`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `PLAY_SERVICE_ACCOUNT_JSON`.

## iOS
Blocked on the Apple Developer account and final bundle ID. Until then tick `ios_compile_check` when running **Pipeline** manually (no signing).

## Rollback
Play: halt the staged rollout, or promote the previous build. Keep the last good AAB artifact.

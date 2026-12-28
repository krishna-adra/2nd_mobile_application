# Releasing

See `docs/2ndCareers_Release_Pipeline_Guide.pdf` for the full design.

## Android (works once the Play secrets exist)
0. Before a release: run `flutter pub outdated` and update packages locally (`flutter pub upgrade`, test, commit). Major bumps need a manual check. Look at the action versions in `.github/workflows/pipeline.yml` a couple of times a year.
1. Make sure `main` is green (Pipeline workflow).
2. `git tag v1.2.0 && git push origin v1.2.0` (or run **Pipeline** manually with `release_android` ticked).
3. The AAB is built, signed with the upload key, and uploaded to Play **internal** testing (status `draft` until the app has had a first manual release; switch the dispatch input to `completed` afterwards).
4. Promote to production in Play Console (staged rollout 10% -> 50% -> 100%).

Version name = tag, build number = GitHub run number. AAB, `mapping.txt` and Dart symbols are kept as artifacts for 30 days.

## GitHub secret (Environment `staging`)
Only one secret: **`ENV_FILE`**, in env format, one `KEY=VALUE` per line. It contains the normal app
config (same as `.env`) **plus** release-only keys prefixed `CI_`.

The pipeline writes every non-`CI_` line to the app's `.env` (this file is bundled inside the app!),
fails the build if any `CI_` line would end up in it, and builds the keystore, `key.properties`,
Play service-account JSON and `dart_defines.json` from the rest.

Required `CI_` lines (never put these in your local `.env`):
```
CI_ANDROID_KEYSTORE_BASE64=<base64 -w0 upload.jks>
CI_ANDROID_STORE_PASSWORD=...
CI_ANDROID_KEY_PASSWORD=...
CI_ANDROID_KEY_ALIAS=upload
CI_PLAY_SERVICE_ACCOUNT_BASE64=<base64 -w0 service-account.json>
```
Update the secret from a combined file, without committing it:
`cat .env ci-secrets.env | gh secret set ENV_FILE --env staging`  (keep `ci-secrets.env` outside git).

## iOS
Blocked on the Apple Developer account and final bundle ID. Until then tick `ios_compile_check` when running **Pipeline** manually (no signing).

## Rollback
Play: halt the staged rollout, or promote the previous build. Keep the last good AAB artifact.

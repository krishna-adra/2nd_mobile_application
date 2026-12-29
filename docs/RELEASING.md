# Releasing

See `docs/2ndCareers_Release_Pipeline_Guide.pdf` for the full design.

## Android (works once the Play secrets exist)
0. Before a release: run `flutter pub outdated` and update packages locally (`flutter pub upgrade`, test, commit). Major bumps need a manual check. Look at the action versions in `.github/workflows/pipeline.yml` a couple of times a year.
1. Make sure `main` is green (Pipeline workflow).
2. Every green push to `main` is tagged automatically (`vMAJOR.MINOR.PATCH`): the `pubspec.yaml` version when it is newer than the latest tag, otherwise the latest tag with the patch number + 1. To change the major or minor version, bump `version:` in `pubspec.yaml`. A tag made by the workflow does not start the release; to ship it, run **Pipeline** manually, choose that tag as the ref and tick `release_android`. You can also push a tag yourself: `git tag v1.2.0 && git push origin v1.2.0` releases straight away.
3. The AAB is built, signed with the upload key, and uploaded to Play **internal** testing (status `draft` until the app has had a first manual release; switch the dispatch input to `completed` afterwards).
4. Promote to production in Play Console (staged rollout 10% -> 50% -> 100%).

**Bumping the version.** The workflow only adds 1 to the last number (`1.0.1` -> `1.0.2`). To start a new minor or major version, change `version:` in `pubspec.yaml` before merging to `main`, e.g. `version: 1.1.0+1` -> next tag `v1.1.0`, then `v1.1.1`, ...; `version: 2.0.0+1` -> `v2.0.0`, then `v2.0.1`, ... The part after `+` is ignored. The app shows the installed version (`Version 1.0.1 (42)`) at the bottom of the account menu; it is the tag and the run number only for builds made from a tag, a debug or local build shows the `pubspec.yaml` version.

Version name = tag, build number = GitHub run number. AAB, `mapping.txt` and Dart symbols are kept as artifacts for 30 days.

## GitHub secrets (Environment `main`)
One secret per key, named exactly like the key in `.env`, so *Settings > Environments > main* shows what is configured.
The pipeline writes them into the app's `.env` (and generates `dart_defines.json` from it). Empty/unset keys are skipped.

**App config** (same names as `.env`): `API_BASE_URL`, `CDN_BASE_URL`, `DISCOURSE_URL`, `SUPPORT_EMAIL`, `TERMS_URL`,
`PRIVACY_URL`, `SITE_URL`, `SHARE_BASE_URL`, `PLACES_REFERER`, `GOOGLE_PLACES_KEY`, `RAZORPAY_KEY_ID`,
`CRYPTO_SECRET_KEY`, `EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS`. Optional: `USE_MOCK`, `GOOGLE_PLACES_ANDROID_KEY`, `GOOGLE_PLACES_ANDROID_CERT`.

**Android release** (release-only, never in `.env`; the build fails if missing):

| Secret | Content |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | upload keystore, `base64 -w0 upload.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | store password |
| `ANDROID_KEY_ALIAS` | key alias |
| `ANDROID_KEY_PASSWORD` | key password |
| `PLAY_SERVICE_ACCOUNT_JSON` | Google Play service-account JSON key |

Add a secret: `gh secret set NAME --env main < file` (or the GitHub UI). A **new app config key** also needs its name
added to the `env:` block and `APP_KEYS` of the "Write config" step in `.github/workflows/pipeline.yml`.
Everything in the bundled `.env` is readable from the app: never put server-side secrets in it.

## iOS
Blocked on the Apple Developer account and final bundle ID. Until then tick `ios_compile_check` when running **Pipeline** manually (no signing).

## Rollback
Play: halt the staged rollout, or promote the previous build. Keep the last good AAB artifact.

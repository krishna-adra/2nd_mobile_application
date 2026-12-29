# Deep links (Android App Links and iOS Universal Links)

Links shared from the web app or the mobile app open in the app when it is installed, and in the browser otherwise. The app listens with the `app_links` package (`lib/services/common/deep_link_service.dart`).

## Link formats (from the web repo)

Ids in paths are the web's `encryptData(...)`: the value is JSON-encoded, AES-256-CBC encrypted (key = SHA-256 of the secret, iv = first 16 bytes of SHA-256 of `secret:iv`, PKCS7) and written as one base-62 number. The Dart port is `lib/utils/url_crypto.dart` (same output as crypto-js, checked with vectors in `test/deep_links/url_crypto_test.dart`). The secret is the web's `NEXT_PUBLIC_URL_CRYPTO_SECRET_KEY`, passed as the `CRYPTO_SECRET_KEY` define.

| Link | Opens in the app |
|---|---|
| `/professional/jobs/{all_jobs,saved_jobs,recommended_jobs,applied_jobs}/<enc({job_id})>` | Job detail (professional) |
| `/professional/learning/<enc(event_slug)>` | Event detail (professional) |
| `/employer/pool/<enc(professional_id)>` | Pool profile (employer) |
| `/professional_shared_job?id=<s3 id>` (backend `public_url` of a job) | Job detail: the app reads `job_id` from the web's public `/api/s3_jobs?id=` |
| `/shared_professional_profile?id=<s3 id>` (backend `public_url` of a pool profile) | Pool profile (employer): `professional_id` from `/api/s3_profile?id=` |
| `/create_sub_user_password?email_id=<base64 email>` (sub-user invite) | Reset password screen for that email, no token. Public: opens signed out, without the sign-in redirect |
| `/professional/community[?sso=&sig=]` | Community page (professional). With `sso` and `sig` the app calls `GET /sso?sso=&sig=&email_id=` and opens the returned `redirect_url` in the browser |
| `secondcareers://<web path>` (e.g. `secondcareers://professional/jobs/all_jobs/<enc>`) | Same as the https link, fallback scheme |

Not opened in the app: `/professional/learning/external_event?evt=` (no data without the listing) and any other path; those stay in the browser.

Behaviour: signed out, the link is kept and the login screen opens, then the link continues after login. A link for the other role (a job link while signed in as employer, or the reverse) shows a message. During the splash, the link waits. The same link is never pushed twice. A link on one of the claimed paths with a bad id or unreadable shared page shows "This link is not valid"; it is not sent to the browser because Android would route it straight back to the app.

## Configuration

| Where | Name | Purpose |
|---|---|---|
| `.env` | `SHARE_BASE_URL` | Web origin, same as `NEXT_PUBLIC_URL_SHARE_BASEURL` (default `https://devapp.2ndcareers.com`) |
| `.env` | `CRYPTO_SECRET_KEY` | Same as `NEXT_PUBLIC_URL_CRYPTO_SECRET_KEY`; without it ids cannot be read |
| `android/gradle.properties` | `DEEP_LINK_HOST` | Optional. The manifest host (`${deepLinkHost}`) is derived from `SHARE_BASE_URL` in `.env` by `android/app/build.gradle.kts`; this overrides it. Gradle also reads `-PDEEP_LINK_HOST` or the `ORG_GRADLE_PROJECT_DEEP_LINK_HOST` environment variable; set the production host before a release build. |

The manifest claims only the paths above (`pathPrefix`), plus the `secondcareers` scheme. Flutter's own deep linking is turned off (`flutter_deeplinking_enabled=false`) so `app_links` is the only handler.

## What the web team must host

Android verifies the app against `https://<host>/.well-known/assetlinks.json` (no redirect, `Content-Type: application/json`, HTTP 200). This is a web change; this repo cannot make it. In the Next.js app add the file `public/.well-known/assetlinks.json` (Next serves `public/` as-is):

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.secondcareers.second_careers",
      "sha256_cert_fingerprints": [
        "<SHA-256 of the debug key, for developer builds>",
        "<SHA-256 of the upload key, if the APK/AAB is sideloaded>",
        "<SHA-256 of the Play App Signing key, for Play Store installs>"
      ]
    }
  }
]
```

Host it on every web host that appears in links (dev `devapp.2ndcareers.com`, production host). If a proxy or auth middleware sits in front of the site, exclude `/.well-known/*` from it.

### Getting the SHA-256 fingerprints

- Debug key: `keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore -storepass android -keypass android` (look for `SHA256:`), or `cd android && gradlew signingReport`.
- Your own release/upload keystore: `keytool -list -v -keystore <file>.jks -alias <alias>`.
- Play Store builds are re-signed by Google: Play Console > the app > Test and release > App integrity > App signing > "App signing key certificate" > SHA-256. Use that one for production.

Note: `android/app/build.gradle.kts` currently signs release builds with the debug key, so until a real keystore is configured the debug fingerprint is the one that verifies.

## iOS (Universal Links)

App side (already in the repo): `ios/Runner/Runner.entitlements` holds `com.apple.developer.associated-domains` = `applinks:<host>` (dev: `applinks:devapp.2ndcareers.com`; use the host of `SHARE_BASE_URL`, and add one entry per environment host), wired through `CODE_SIGN_ENTITLEMENTS`; `Info.plist` registers the `secondcareers` scheme and sets `FlutterDeepLinkingEnabled` to false (links are read by `app_links`). The Associated Domains capability must also be enabled for the App ID in the Apple Developer account and in Xcode (Signing & Capabilities); both need a Mac.

Web side: iOS verifies the app against `https://<host>/.well-known/apple-app-site-association` (no file extension, HTTP 200, `Content-Type: application/json`, no redirect, no signing). In the Next.js app add `public/.well-known/apple-app-site-association` and make sure Next serves it as JSON (a `headers()` entry in `next.config.js` for that path, since there is no extension). The paths match the Android intent filters:

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["<TEAMID>.com.secondcareers.secondcareers"],
        "components": [
          { "/": "/professional/jobs*" },
          { "/": "/professional/learning*" },
          { "/": "/professional/community*" },
          { "/": "/create_sub_user_password*" },
          { "/": "/employer/pool*" },
          { "/": "/professional_shared_job*" },
          { "/": "/shared_professional_profile*" }
        ]
      }
    ]
  }
}
```

`<TEAMID>` is the 10-character Team ID from the Apple Developer account (Membership). The bundle id is `com.secondcareers.secondcareers` (iOS does not allow underscores, so it differs from the Android package). `components` is the iOS 13+ format; the `*` after each path matches the id and any query, like Android's `pathPrefix` (the `/professional_shared_job?id=` links are covered by the prefix). Apple's CDN caches the file, so changes can take a day to reach devices; for development add `?mode=developer` to the entitlement (`applinks:<host>?mode=developer`) on a device with Developer Mode. Host it on every web host that appears in links, and exclude `/.well-known/*` from any proxy or auth middleware.

Test on a device (Universal Links are not triggered by typing in Safari's address bar; tap a link from Notes or Messages): `xcrun simctl openurl booted "https://devapp.2ndcareers.com/professional/jobs/all_jobs/<enc>"` on the simulator, and `xcrun simctl openurl booted "secondcareers://professional/jobs/all_jobs/<enc>"` for the custom scheme. Status of the file as Apple sees it: `https://app-site-association.cdn-apple.com/a/v1/<host>`.

## Testing (Android)

```
adb shell am start -a android.intent.action.VIEW -d "https://devapp.2ndcareers.com/professional/jobs/all_jobs/<enc>" com.secondcareers.second_careers
adb shell am start -a android.intent.action.VIEW -d "secondcareers://professional/jobs/all_jobs/<enc>"
adb shell pm get-app-links com.secondcareers.second_careers
adb shell pm verify-app-links --re-verify com.secondcareers.second_careers
```

`pm get-app-links` should list the host with `verified` once assetlinks.json is live (Android 12+). Until then, https links open a chooser or the browser; the custom scheme always works. Test cold start (app killed) and warm start (app open), signed in and signed out. Sample ids can be made with the web's `encryptData` or `UrlCrypto(secret).encode({'job_id': 123})`.

## Sharing from the app

The share actions use the same links as the web: job share (`JobActions.share`), the pool share sheet and the post-job share card all send the backend's `public_url` (`/admin_get_public_job_link`, `/public_profile_link`), which is what the web shows in its share modals. They need no change as long as that URL's host equals `SHARE_BASE_URL`.

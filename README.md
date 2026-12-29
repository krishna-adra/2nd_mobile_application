<p align="center">
  <img src="assets/images/brand-wordmark.png" alt="2nd Careers - Infinite Possibilities" width="420">
</p>

<p align="center">
  Job portal app for retired and experienced professionals, and the employers who hire them.<br>
  Flutter &middot; Android &amp; iOS &middot; one app, two roles (professional and employer)
</p>

---

## Overview

2nd Careers helps experienced professionals find their next role, learn, and build a resume with AI agents, and helps employers post jobs, review applicants and search a talent pool. The Next.js web app is the source of truth for behaviour, endpoints, validation messages and payment flows; this app is its mobile counterpart and mirrors the web's structure.

| | |
|---|---|
| Framework | Flutter (Dart `^3.13`), `provider` state, Material 3 with the Manrope font |
| Platforms | Android and iOS only (no web or desktop target) |
| Roles | `professional` and `employer` (sub-admins and recruiters are employer variants); the backend's `user_role` decides the side at login |
| App ids | Android `com.secondcareers.second_careers`, iOS `com.secondcareers.secondcareers` |
| Backend | Same REST API as the web app, configured through `.env` |
| Offline demo | `USE_MOCK=true` runs the whole app on `assets/mock/` fixtures |

## Screenshots

Rendered from the real screens on the offline mock data (`USE_MOCK`), at phone size with the Manrope font. Photos and logos that come from the network show placeholders. Regenerate with `flutter test tool/screenshots/screenshots_test.dart` (see `tool/screenshots/`).

### Professional

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/professional-login.png" width="170" alt="Login"><br><sub>Login</sub></td>
    <td align="center"><img src="docs/screenshots/professional-home.png" width="170" alt="Home"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/professional-jobs.png" width="170" alt="Jobs"><br><sub>Jobs</sub></td>
    <td align="center"><img src="docs/screenshots/professional-job-detail.png" width="170" alt="Job detail"><br><sub>Job detail</sub></td>
    <td align="center"><img src="docs/screenshots/professional-learn.png" width="170" alt="Learn"><br><sub>Learn</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/professional-agents.png" width="170" alt="2C Agents"><br><sub>2C Agents</sub></td>
    <td align="center"><img src="docs/screenshots/professional-job-scout-results.png" width="170" alt="Job Scout results"><br><sub>Job Scout results</sub></td>
    <td align="center"><img src="docs/screenshots/professional-resume-builder.png" width="170" alt="Resume Builder"><br><sub>Resume Builder</sub></td>
    <td align="center"><img src="docs/screenshots/professional-profile.png" width="170" alt="Profile and resume tabs"><br><sub>Profile and resume tabs</sub></td>
    <td align="center"><img src="docs/screenshots/professional-private-details.png" width="170" alt="Private Profile Details"><br><sub>Private Profile Details</sub></td>
  </tr>
</table>

### Employer

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/employer-login.png" width="170" alt="Sign up"><br><sub>Sign up</sub></td>
    <td align="center"><img src="docs/screenshots/employer-home.png" width="170" alt="Home"><br><sub>Home</sub></td>
    <td align="center"><img src="docs/screenshots/employer-post-job.png" width="170" alt="Post a job"><br><sub>Post a job</sub></td>
    <td align="center"><img src="docs/screenshots/employer-applicants.png" width="170" alt="Applicants"><br><sub>Applicants</sub></td>
    <td align="center"><img src="docs/screenshots/employer-applicant-locked.png" width="170" alt="Free plan: locked data"><br><sub>Free plan: locked data</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/employer-pool.png" width="170" alt="Talent pool"><br><sub>Talent pool</sub></td>
    <td align="center"><img src="docs/screenshots/employer-pricing.png" width="170" alt="Pricing (Free plan)"><br><sub>Pricing (Free plan)</sub></td>
    <td align="center"><img src="docs/screenshots/employer-profile.png" width="170" alt="Profile"><br><sub>Profile</sub></td>
  </tr>
</table>

## Screens and views

Bottom navigation differs per role. Every screen lives in `lib/app/<role>/<area>/`.

### Everyone (sign in and sign up)

| View | What it does |
|---|---|
| Splash, onboarding, pathway | Intro slides, then choose Professional or Employer |
| Login, forgot and reset password, check email | Email and password sign-in, verification mail with a resend timer |
| Professional sign-up | Account, About you, Career story, success (location mismatch confirm) |
| Employer sign-up | Account, company details, success |

### Professional (tabs: Home, Jobs, Learn, Agents, Me)

| Area | Views |
|---|---|
| **Home** | Recommended jobs carousel, profile strength, 2C Agents row, guided tour |
| **Jobs** | All, recommended, saved and applied jobs; filters and sort; job detail; apply flow (profile-not-ready sheet, Job-Customised resume sheet, resume and cover letter sheet) |
| **Learn** | Resources, live events and questions, on-demand videos, book and pay, community (2C Exchange) |
| **Agents** | **Job Scout** (chat, results with Best/Good/Close match badges, filters, past and saved searches, Excel export) and **Resume Builder** (Navi chat, live profile with word-diff compare, templates, customised resume per job, previous conversations, private profile details) |
| **Me (profile)** | Photo, personal details, resume card with three tabs (Your Resume, 2C Resume, Customised Resume), About, Experience, Education, Skills, Preferences, Languages, Additional information, social links, intro video, Private Profile Details |
| **More** | Account menu with app version, notifications, pricing, help and help videos, Navi assistant |

### Employer (tabs: Home, Applicants, Pool, Me)

| Area | Views |
|---|---|
| **Home** | Job posts with status and sort, remaining posts, job details and menu, guided tour |
| **Post a job** | Four-step form, templates, drafts, preview, publish, edit |
| **Applicants** | List with filter and sort, applicant detail with documents, best fit, shortlist, reject, notes, invite to interview (with attachments); locked candidate data on the free plan |
| **Pool** | Talent pool with filters, profile, invite, share |
| **Me (profile)** | Organisation and about edit, logo, team users (add, assign job, delete), plan |
| **Pricing and payments** | Plans (Free trial for India, Express, Premium, Platinum), checkout, in-app payment WebView, success, failure and pending states |
| **More** | Notifications, help |

> Design source: the app wireframe (a Design canvas artifact) holds every screen above, including loading, empty and error states. Ask the team for access.

## Architecture

### Layers

```
 Screens (lib/app)            what the user sees; one folder per feature
      |  watch / read
 Stores (lib/store)           ChangeNotifier state, one per feature, scoped to the session
      |  call
 Services (lib/services)      one service per backend domain, on top of ApiClient
      |  parse
 Models (lib/models)          typed models with fromJson
      |
 ApiClient + endpoints        token refresh, errors, mock mode; paths only in ApiEndpoints / EmployerEndpoints
```

Widgets in `lib/components` are reusable and know nothing about routes. Static UI text and options come from `assets/json` through `lib/json`, so copy matches the web.

### Folder structure

```
2ndcareers-flutter/
  lib/
    main.dart                     start-up: config, orientation, error handling
    app/                          screens, routes, guard, providers        [web: app/]
      app.dart                    MaterialApp, theme, deep-link handling
      auth/                       splash, onboarding, login, sign-up, password screens
      common/                     app routes, role routes, AuthGuard, providers, offline screen
      professional/
        shell/                    bottom-tab shell (Home, Jobs, Learn, Agents, Me)
        home/  jobs/  learn/  agents/  community/  profile/
        pricing/  notifications/  help/
      employer/
        shell/                    bottom-tab shell (Home, Applicants, Pool, Me)
        home/  post_job/  applicants/  pool/  profile/  pricing/
        notifications/  help/  auth/
        employer_<area>_routes.dart + employer_<area>_providers.dart per area
    components/                   reusable widgets                         [web: components/]
      common/                     buttons, cards, chips, fields, layout, media, nav (account drawer,
                                  version label), sheets, skeleton loaders
      auth/  professional/  employer/    feature widgets (agents/resume, jobs/apply, profile tabs,
                                         free_plan locks, tour, ...)
    services/
      api/                        ApiClient, ApiEndpoints, EmployerEndpoints, mock fixtures, errors
      auth/  common/              auth calls, deep links, downloads, permissions, places
      professional/  employer/    one service per domain (jobs, profile, scout, resume builder,
                                  resume tailor, apply, SIL tracking, pricing, pool, ...)
    store/                        ChangeNotifier stores: common/ professional/ employer/
    models/                       typed models: common/ professional/ employer/
    json/                         loaders for static UI data in assets/json
    validate/                     form validators with the web's messages
    utils/                        token and flag storage, url_crypto (AES port), toast, links,
                                  file pickers, text to PDF, Excel export, payment helpers
    stylesheet/                   AppColors, AppText, AppSpacing, AppRadius, AppShadows, AppTheme
    public/                       AppIcons, AppImages, AppSvgs registries (no raw asset paths)
    config/                       AppConfig (.env, dart-define, defaults), CDN urls
  assets/
    json/                         static UI data (tour, pricing, agents, resume builder ...)
    mock/                         API fixtures for mock mode (no real data)
    images/  icons/  fonts/       brand logo, illustrations, Manrope font
  test/                           about 1,100 tests: stores, requests, screens, deep links, payments, perf
  docs/                           PROJECT_DOCUMENTATION.md, RELEASING.md, deep-links.md, guides
  tool/                           gen_brand_assets.py (app icon and splash generator)
  android/  ios/                  native projects (signing, deep links, permissions)
  .github/workflows/pipeline.yml  CI: checks, debug build, version tag, Play release
```

Conventions: design tokens only (no raw colours), icons via `AppIcons`, images via `AppImages`, endpoints via `ApiEndpoints` / `EmployerEndpoints` (never raw strings), one widget per file, tokens only in secure storage. See `docs/PROJECT_DOCUMENTATION.md` for the full guide.

## Getting started

```
flutter pub get
# create .env in the project root (see Configuration below); the build fails without the file
flutter run
```

```
flutter analyze
flutter test
```

Releases: every green push to `main` gets a version tag, and a tag builds a signed bundle for Google Play. See `docs/RELEASING.md`.

## Documentation

| File | Contents |
|---|---|
| `docs/PROJECT_DOCUMENTATION.md` | Full project guide: architecture, state, API client, payments, testing |
| `docs/CLIENT_TECHNICAL_APPROACH.md` | Technical approach for stakeholders |
| `docs/RELEASING.md` | Release pipeline, secrets, versioning, rollback |
| `docs/deep-links.md` | App Links, Universal Links and the `secondcareers://` scheme |

---

# Reference

## Platforms

iOS and Android only. Desktop (Windows, macOS, Linux) and web are not supported: the repository has only `android/` and `ios/`, and `.metadata` lists only those two. iOS can only be built on a Mac (Xcode); on Windows you can build and run the Android app, and edit the iOS files. See Permissions and `docs/deep-links.md` for the iOS settings.

To stop the IDE offering desktop and web devices on a developer machine, run once:

```
flutter config --no-enable-windows-desktop --no-enable-web --no-enable-linux-desktop --no-enable-macos-desktop
```

This is a global Flutter setting: it affects every Flutter project on that machine.

iOS identifiers: bundle id `com.secondcareers.secondcareers` (iOS bundle ids cannot contain underscores, so it differs from the Android `applicationId` `com.secondcareers.second_careers`), display name `2nd Careers`, deployment target iOS 15.0 (image_picker_ios needs 15.0, file_picker 14.0). Release steps on a Mac: open `ios/Runner.xcworkspace`, set the Team under Signing & Capabilities, enable the Associated Domains capability (the entitlements file is already wired), run `pod install` in `ios/` if Xcode does not, then Product > Archive. Regenerate the icon set with `python tool/gen_brand_assets.py --ios`.

## Configuration

All settings are read through `AppConfig` (`lib/config/app_config.dart`). Each value resolves in this order: the `.env` file, then a `--dart-define` of the same name, then the built-in default (dev environment). Empty values fall through to the next source.

Set up:

```
# create .env in the project root with the keys below; it is listed in pubspec.yaml assets, so the build fails without the file
flutter run
```

`.env` is gitignored, so it is not in the repository: copy it from another machine or create it with the keys in the table below. The app loads `.env` at startup; if it is missing or empty it still starts using `--dart-define` values and defaults, with a debug-only console warning. Changes need a rebuild or restart (assets are bundled). `--dart-define-from-file=dart_defines.json` still works as a fallback (also gitignored).

| Key | Purpose |
|---|---|
| `USE_MOCK` | `true` runs offline on `assets/mock/` data |
| `API_BASE_URL` | Backend address (default dev API) |
| `CDN_BASE_URL` | Media CDN for images and files (trailing slash optional) |
| `DISCOURSE_URL` | 2C Exchange community link |
| `SUPPORT_EMAIL`, `TERMS_URL`, `PRIVACY_URL` | Support mailbox and legal pages |
| `SITE_URL` | Web app address, base of the Razorpay checkout page |
| `SHARE_BASE_URL` | Web origin of shared links; Gradle derives the Android App Links host from it (override with `DEEP_LINK_HOST` in `android/gradle.properties` or `-PDEEP_LINK_HOST`) |
| `PLACES_REFERER` | Web origin sent as `Referer` with the Places key |
| `GOOGLE_PLACES_KEY` | Location autocomplete key; empty gives plain text input |
| `GOOGLE_PLACES_ANDROID_KEY`, `GOOGLE_PLACES_ANDROID_CERT` | Optional Android-restricted Places key and its signing SHA-1 |
| `RAZORPAY_KEY_ID` | Razorpay public key id; empty disables in-app checkout |
| `CRYPTO_SECRET_KEY` | Reads ids in shared links (same as the web's `NEXT_PUBLIC_URL_CRYPTO_SECRET_KEY`) |
| `EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS` | JSON list of employer user ids who see the about-company box, e.g. `[12,34]` |

Security: `.env` is bundled into the app binary, so it must never hold server-side secrets. `GOOGLE_PLACES_KEY` and `CRYPTO_SECRET_KEY` (like their `NEXT_PUBLIC_*` twins in the web bundle) can be recovered from the APK by anyone; restrict the Google key in Google Cloud and treat the crypto key as public.

## Location autocomplete

Every location input (signup, profile, employer signup/post job/billing, pool and applicant filters) is `LocationField` (`lib/components/common/fields/`). It calls the Google Places REST web service (legacy `place/autocomplete` + `place/details`, `package:http`) in `lib/services/common/places_service.dart`, the same API the web app's key is enabled for. The key is read from the `GOOGLE_PLACES_KEY` setting (the web's `NEXT_PUBLIC_URL_GOOGLE_PLACES_KEY`); never commit it. Set it in `.env` (see Configuration).

Google Cloud setup (otherwise the sheet shows Google's own status, e.g. `REQUEST_DENIED: ...`):

- The web key works from the app as is when its API restriction includes the **Places API** (legacy web service). `PLACES_REFERER` (the web app origin, e.g. the web's `NEXT_PUBLIC_URL_SHARE_BASEURL`) is sent as `Referer` in case the key is HTTP-referrer restricted.
- The Places API (New) is blocked for the web key, so the app does not use it.
- If the web key is ever rejected (REQUEST_DENIED, "referer restrictions"), ask the backend / Google Cloud admin for a second key restricted to Android apps (package `com.secondcareers.second_careers` + SHA-1 of the signing key) with the Places API enabled, and pass it as `GOOGLE_PLACES_ANDROID_KEY`. When present it is preferred and no Referer is sent. For such a key also set `GOOGLE_PLACES_ANDROID_CERT` (the SHA-1 hex without colons); the app then sends `X-Android-Package` and `X-Android-Cert` headers, which Google checks for app-restricted keys on REST calls.


Tapping the field opens a search sheet (300ms debounce, one session token per search, optional `countryCode`). The chosen place maps like the web: `city` = first component's long name, `country` = component typed `country` (`PlacePick`); a place must be picked, typed text is not accepted. Without a key the sheet falls back to the free Photon (OpenStreetMap) search so mock mode and tests keep working. Search/details failures show Google's status and message in the sheet.

## Employer side

The same app serves employers. The web has one login: the backend's `user_role` in the `/login` response decides the side (`employer`, `employer_sub_admin` and `recruiter` all mean employer), so the login screen is shared and routes by role. The role lives in `RoleStore` (persisted flag in secure storage, default professional); `ApiClient.role` follows it, so every call sends `x-role` and the matching token. Tokens are stored per role (`TokenStorage`, professional key unchanged); sign-out clears all tokens and returns the role to professional. The splash, `AuthGuard` and post-login routing (`app/common/role_routes.dart`) all go by role; employers with a missing or lapsed plan land on pricing (web `requiresUpgrade`) and, while the payment is incomplete, the shell opens pricing and the drawer offers only Sign out.

```
lib/app/employer/
  employer_routes.dart              EmployerRoutes: every shared route name (all start /employer-)
  employer_route_registry.dart      one builder per area (complete; do not edit)
  employer_provider_registry.dart   one provider list per area (complete; do not edit)
  shell/    employer_shell.dart, employer_tabs.dart (tab bodies), employer_shell_providers.dart
  home/ post_job/ applicants/ pool/ profile/ pricing/ help/ notifications/ auth/
            employer_<area>_routes.dart + employer_<area>_providers.dart, owned by that area
lib/components/employer/nav/        EmployerTopBar, EmployerAccountDrawer, EmployerTabHost
lib/store/employer/                 EmployerNavStore, EmployerNotificationsStore
lib/models/employer/                employer_plan.dart (plan gating rules from the web)
lib/services/api/employer_endpoints.dart   every employer endpoint path
assets/mock/employer/               employer fixtures (mock mode)
```

Each area owns two files, so feature agents never edit the same file. Where to plug in:

| What | File | How |
|---|---|---|
| A tab screen | `app/employer/shell/employer_tabs.dart` | replace the tab's `EmployerTabHost(...)` line with the screen (renders its own `EmployerTopBar`, no Scaffold) |
| A route | `app/employer/<area>/employer_<area>_routes.dart` | add `EmployerRoutes.x => const XScreen(),` to the switch |
| A store | `app/employer/<area>/employer_<area>_providers.dart` | return `sessionScoped((_) => XStore(XService(api)))` |
| An endpoint | `services/api/employer_endpoints.dart` | already complete; reuse `EmployerEndpoints.x`, never raw strings |
| A new route name | `app/employer/employer_routes.dart` (shared) or a local constant class in the area folder | |
| Models, services, json, validators | `models|services|store|json|validate/employer/` | create the folder with its first file |

Mock mode (`USE_MOCK=true` in `.env`): employer calls read `assets/mock/employer/<endpoint>.json` first and fall back to the shared fixture. Signing in with an email that starts with `employer` returns the employer login fixture. New folders under `assets/` must be listed in `pubspec.yaml` (asset folders are not recursive).

Employer sign-up (two steps, resumed from login), pricing, checkout and help are built: the Employer card on the pathway screen starts sign-up, `EmployerPricingScreen` / `EmployerCheckoutScreen` use `/get_checkout_status`, `/get_checkout_user` and `/create_new_checkout_session`, and help reuses the professional help screens. Not wired yet: the employer Navi screen (`EmployerRoutes.navi`), and every tab, page and sheet listed in the `App-Emp-*` boards.

## Required / optional field markers

Every labelled input uses the one `FieldLabel` (`lib/components/common/fields/field_label.dart`) and a `FieldRequirement` (`required`, `optional`, `none`). Required shows a red `*` (`AppColors.error`) after the label, optional a muted "(optional)" (`AppColors.subtle`); screen readers hear "label, required" / "label, optional". The web marks only mandatory fields (a red `*` via `is_mandatory`, `brand_mandatory_color`); where the web json has no flag, the marker follows the web validators in `validate/*.js`, which win over json flags. Pass `requirement:` to `AppTextField`, `SelectField`, `MultiSelectField`, `LocationField`, `MonthField`, `ProfileTextField`, `ProfileSelectField`, `ApplicantsTextArea`, `HomeFeedbackField`, `FieldFrame`, `PostTextArea`, `PostChoiceGroup` and `PostFieldLabel`; never write ` *` or `(optional)` into a label string. Filters, search boxes and read-only values stay `none`.

Rules: tokens only (no raw colors), icons via `AppIcons`, images via `AppImages`, endpoints via `ApiEndpoints`, one widget per file, tokens stored only in secure storage.

## Guided tours

Same logic as the web's `components/joy_ride` (`@sjmc11/tourguidejs`), run by `TourRunner` (`tutorial_coach_mark`) with the web's steps from `assets/json/tour.json` (professional: `home`, `profile`) and `assets/json/employer/tour.json` (employer: `home`, `pool`). Targets are `TourKeys` (`components/professional/tour/`); a `body` step is a centred card.

| Tour | Where | Starts when (web flag) | Raised by |
|---|---|---|---|
| Professional home | Home tab | `show_home_joy_ride`, Home loaded, profile overlay not due or open | `/professional_updated_home` error_code 200 |
| Professional profile | Profile tab | `show_profile_joy_ride`, profile loaded, overlay not due or open | same 200 as Home |
| Employer home | Home tab | `show_home_joy_ride`, dashboard loaded | `/get_new_home_dashboard` error_code 200 (also raises pool) |
| Employer pool | Pool tab | `show_pool_joy_ride`, first page has profiles | same 200 as employer Home |

- `TourStore` keeps the flags per account (hash of e-mail + role) in secure storage (`FlagStorage`; the web uses the `project_log` cookie, the app has no cookies). Finish and Skip clear the flag and remember it as done, so the tour never starts by itself twice, and another user on the same device still sees theirs once. Sign-out keeps the saved flags.
- `TourGate` (one per tour) starts the runner only when the flag is set, the tab is showing, the data is loaded, no other route (sheet, dialog, page) covers the screen and nothing blocks it (`isBlocked`: the profile overlay). Order on the professional Home: profile overlay, then the tour, then the notification permission sheet (once, after the tour).
- The card follows tourguidejs: centred title, italic text, Back (hidden on the first step), step dots with `1/5`, Next / Finish; overlay black-ish at 50%; clicks on the highlighted widget are blocked. The app adds a Skip button (the web has none).
- Adding a tour: add steps to the JSON, a `TourKeys` entry and `byId` case, a flag in `tour_store.dart`, and a `TourGate` next to the screen. The "Take a tour of our platform" button goes to Help, as on the web.
- Tests: `test/tour_json_test.dart` (steps equal the web, table-driven), `tour_store_test.dart`, `tour_runner_test.dart`, `employer_tour_test.dart`.

## Employer payments (in-app WebView)

Check out creates the session with `/create_new_checkout_session` (the web's payload) and opens `PaymentWebViewScreen` (`webview_flutter`). Stripe and Express orders open the `url` the backend returns; a Razorpay subscription (paid plan, India) gets the `id`, and the app loads a small page that opens Razorpay's `checkout.js` exactly as the web does (needs `RAZORPAY_KEY_ID`, the web's public `NEXT_PUBLIC_URL_RAZORPAY_KEY_ID`). The web sends no `success_url`/`cancel_url`: the backend decides them and the browser lands on the web's `/checkout_success?user_id&from&session_id&by_razorpay` or `/checkout_failure?...&reason`. The WebView intercepts those two paths (`PaymentReturn.tryParse`, any host except stripe.com and razorpay.com), never loads them, and replaces itself with `PaymentSuccessScreen` or `PaymentFailureScreen`. UPI, wallet, `intent://`, `tel` and `mailto` links go to other apps (`utils/payment_url_policy.dart` allowlist); the bar has close, the host with a lock and "Open in browser". Success reports `/update_checkout_status` like the web, then polls `/get_checkout_status` with backoff (`EmployerPaymentStore`: Stripe about 10 s, Razorpay about 70 s) and ends as paid (refreshes plan and account) or "Payment pending". `SITE_URL` is the web origin used as the base of the Razorpay page.

## External links, sharing and video

`lib/utils/external_link.dart` is the one place that opens links: `openUrl` (scheme whitelist http/https/mailto/tel, bare hosts get `https://`, `canLaunchUrl` check, error toast), `openEmailApp`, `openInboxApp`. `lib/utils/share_link.dart` wraps `share_plus` (falls back to copying). Support email, terms and privacy URLs live in `AppConfig` (`SUPPORT_EMAIL`, `TERMS_URL`, `PRIVACY_URL`, defaults match the web env). Android: `INTERNET` permission and `<queries>` for https/http/mailto/tel are in the main manifest.

On-demand videos play in-app (`VideoPlayerScreen`). As on the web, the video address is the post's `share_url` (not `join_url`): YouTube plays with `youtube_player_iframe`, direct files and HLS with `video_player` (own controls and fullscreen); anything else, or any playback error, shows "Open in browser". `ExpandableText` (`components/common`) is the shared "Read more / Read less" text.

## Deep links

Web share links open in the app (Android App Links, iOS Universal Links and the `secondcareers://` scheme); see `docs/deep-links.md` for formats, the `SHARE_BASE_URL` / `CRYPTO_SECRET_KEY` defines, `DEEP_LINK_HOST` and the `assetlinks.json` and `apple-app-site-association` files the web must host.

## Known gaps

Social sign-in, Vimeo playback in-app (opens in the browser), real push delivery (needs a Firebase project; only the notification permission is handled), iOS build and signing (the project is set up but has never been built: no Mac was available), and sharing an event link (the web has no event share and its event slug is encrypted).


Profile photo and logo sheets: Camera uses `image_picker` (`utils/camera_capture_service.dart`, `utils/pick_camera_photo.dart`; 1600px wide, quality 85) and feeds the same `PickedDocument` validation and upload as the gallery. Camera access goes through `PermissionGate` first (see Permissions). Delete icons use `BusyIconButton` with per-item keys in `ProfileStore.isBusy` (`ProfileBusyKeys`).


## Downloads

Every file the user downloads goes through `DownloadService` (`lib/services/common/download_service.dart`): `download(bytes)` for generated files (the Job Scout Excel), `downloadUrl(uri)` for files on a server. Call sites use `DownloadTrigger` / `runUrlDownload` (`lib/utils/download_trigger.dart`): the button shows a spinner and percent, then a snackbar offers Open and Share, or Retry (with "Open in browser" only as a fallback after a failure). The browser is never the primary action for a file.

- URL downloads (`download_fetcher.dart`) stream with `package:http`, follow redirects by hand (301/302/303/307/308, max 10) so signed S3/CDN links work, and send request headers (the Bearer token) only to the API host. File name: caller's, else Content-Disposition, else the URL path, else `download` + the MIME extension. Failures (HTTP status, no network, timeout, empty file) show a Retry snackbar and a "Download failed" notification.
- Android 10+ (API 29+): `MainActivity` (`DownloadsChannel.kt`) inserts into `MediaStore.Downloads`, so the file is in the public **Download** folder and no storage permission is needed. A taken name becomes `name (1).ext`. The bytes written are compared with the file size and a mismatch fails the download.
- Android 9 and below: written to the public Download directory; `WRITE_EXTERNAL_STORAGE` (manifest `maxSdkVersion=28`) is requested through `PermissionGate` (`AppPermission.downloads`) before anything is written. A refusal ends the download and is asked again next time. Opening uses a `FileProvider` limited to `Download/`.
- iOS: there is no shared folder, so the share sheet ("Save to Files") is used and no notification is posted.
- Notifications (`flutter_local_notifications`, channel "Downloads"): "Preparing name…" (determinate when the size is known), then "Download complete" whose tap opens the file; started lazily on the first download, and a cold start from a tap is handled in `main.dart`. The notification permission (Android 13+) goes through `PermissionGate` and never blocks the download; when it is declined only the snackbar shows.
- Names: Job Scout live `career_2C_agent_jobs.xlsx`, past searches `<job_role>_<date>.xlsx`.

## Permissions

One helper asks for every runtime permission: `PermissionGate.ensure(context, AppPermission.x)` (`lib/services/common/permission_gate.dart`) with the explainer `PermissionSheet` (`components/common/sheets/`, copy in `permission_copy.dart`). Granted: continue. Denied: explainer ("Allow" / "Not now"), then the OS dialog; refused: toast. Permanently denied or restricted: sheet with "Open settings"; when the app resumes the status is re-checked and the original action continues if it is now granted.

| Permission | Declared in AndroidManifest | Why | Asked |
|---|---|---|---|
| `POST_NOTIFICATIONS` (API 33+) | yes | job match and application alerts (no push delivery yet, no Firebase) | once after the first Home load (after the tour), and from `NotificationPrompt.enable` |
| `CAMERA` | yes, plus `uses-feature camera required=false` | Camera button of the profile photo and employer logo sheets (`pickCameraPhoto`) | when Camera is tapped |
| `INTERNET` | yes | API | n/a |
| `READ_MEDIA_IMAGES` (API 33+) | yes | Gallery of the photo and logo sheets (`pickGalleryPhoto`): asked before the photo picker opens or any image is read. `Permission.photos` | when Gallery is tapped, every time until granted |
| `READ_EXTERNAL_STORAGE` (`maxSdkVersion=32`) | yes | Android 12 and below: Gallery and Files (resumes, cover letters, invite attachments, signup resume). `Permission.storage` | when Gallery or Files is tapped |
| `WRITE_EXTERNAL_STORAGE` (`maxSdkVersion=28`) | yes | Android 9 and below: saving downloads to the public Download folder (`AppPermission.downloads`, see Downloads). Android 10+ needs none (MediaStore) | when a download starts, every time until granted |

**Per Android version** (`AppPermission.resolve`, API level via `device_info_plus`): Camera: `CAMERA` on every version. Gallery: API 33+ `READ_MEDIA_IMAGES` (`Permission.photos`), API 32 and below `READ_EXTERNAL_STORAGE` (`Permission.storage`; on 13+ `Permission.storage` always reports denied and `Permission.photos` is empty below 13, hence the branch). Files (documents through the Storage Access Framework): API 32 and below storage, API 33+ **no permission** (the gate passes straight through). iOS: Camera and Photos only; the document picker needs none. Android 14 partial access (`limited`) counts as granted and the picker opens (`READ_MEDIA_VISUAL_USER_SELECTED` is not declared). No video picker exists, so `READ_MEDIA_VIDEO` is not declared.

Contract: nothing is opened or read before the gate returns granted or limited; the status is read from the OS on every attempt (never cached); a refusal (OS dialog or "Not now") shows a toast ("Photo access is off. Allow it to choose a photo.") and is not remembered, so the next upload asks again; permanently denied opens the settings sheet and continues by itself on resume; after a grant the action continues without a second tap. Pickers are reached only through `utils/pick_file.dart` (`pickValidatedFile`, `pickGalleryPhoto`) and `utils/pick_camera_photo.dart`; `test/pick_entry_points_test.dart` fails if any other file calls `FilePicker` / `ImagePicker(` directly.

Declaring `CAMERA` makes the runtime grant mandatory for `image_picker`'s camera intent, hence the gate before every capture. `permission_handler` can only request permissions that are in the manifest; without the entry it silently reports "permanently denied". Build: `compileSdk` 37, `targetSdk` from Flutter, AndroidX on (permission_handler 13 needs compileSdk 35+). iOS (`ios/`, set up but not yet built on a Mac):

| Where | Setting | Why |
|---|---|---|
| `ios/Runner/Info.plist` | `NSCameraUsageDescription` "We use your camera only to take a photo for your profile picture or logo." | Camera button (`image_picker`, `Permission.camera`) |
| | `NSPhotoLibraryUsageDescription` "We use your photos only to let you choose a picture for your profile or logo." | Gallery button (`Permission.photos`) |
| | `LSApplicationQueriesSchemes`: https, http, mailto, tel, upi, tez, gpay, phonepe, paytmmp, paytm, bhim, credpay, mobikwik, amazonpay | `canLaunchUrl` for the payment allowlist (`lib/utils/payment_url_policy.dart`); keep in sync with `kPaymentExternalSchemes` |
| | `CFBundleURLTypes`: scheme `secondcareers` | custom-scheme deep links (`AppConfig.deepLinkScheme`) |
| | `FlutterDeepLinkingEnabled` false | links are handled by `app_links`, as on Android |
| | `UISupportedInterfaceOrientations` portrait + landscape, `UIRequiresFullScreen` | the app locks itself to portrait in `main.dart`; landscape stays allowed only because the video fullscreen page rotates to landscape (`SystemChrome` cannot rotate to an orientation missing from the plist) |
| | `ITSAppUsesNonExemptEncryption` false | only standard HTTPS encryption, skips the export-compliance question |
| `ios/Runner/Runner.entitlements` | `com.apple.developer.associated-domains` = `applinks:devapp.2ndcareers.com` | Universal Links; change the host per environment (host of `SHARE_BASE_URL`); wired through `CODE_SIGN_ENTITLEMENTS` |
| `ios/Podfile` | `platform :ios, '15.0'`; `GCC_PREPROCESSOR_DEFINITIONS` with `PERMISSION_CAMERA=1`, `PERMISSION_PHOTOS=1`, `PERMISSION_NOTIFICATIONS=1`, all other `PERMISSION_*=0` | `permission_handler` compiles out every permission not enabled (App Store rejects unused permission APIs, ITMS-90683) |

Not needed: `NSPhotoLibraryAddUsageDescription` (the app never saves to the library), notification usage text (iOS has none; the system dialog asks), `UIBackgroundModes` (no push or background work yet). Gallery and Files on iOS use the system photo picker and document picker, which need no permission beyond the plist texts above. Signing and the Associated Domains capability are set in Xcode.

## Performance and release builds

Release build (Android), smallest and fastest output:

```
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols   # for Google Play
```

- `--split-per-abi` writes one APK per CPU (armeabi-v7a, arm64-v8a, x86_64); install the arm64-v8a one on current phones. Play delivers the right split from the app bundle.
- `--obfuscate --split-debug-info=build/symbols` shrinks the Dart AOT code and hides symbol names. Keep `build/symbols` for each shipped version: `flutter symbolize -i <stack trace file> -d build/symbols` turns obfuscated crash stacks back into readable ones. Do not commit it.
- The release build type has R8 minification and resource shrinking on (`android/app/build.gradle.kts`). Keep rules are in `android/app/proguard-rules.pro`: `flutter_local_notifications` (Gson reads its model classes by reflection), the app's own `MethodChannel` classes, and the `FileProvider` used to open downloads. The other plugins ship their own consumer rules. If a release-only crash mentions a missing class or field, add a `-keep` rule there and rebuild.
- Gradle speed settings (parallel, build cache, JVM heap) are in `android/gradle.properties`.
- `USE_MOCK` is for development only. Never pass `--dart-define=USE_MOCK=true` and never put `USE_MOCK=true` in the `.env` of a release build. Everything in `assets/mock/` ships in the app, so it is also a size cost (about 0.3 MB).
- `.env` is bundled as an asset: keep it to the keys in the table above, no comments or unused entries.
- Images in `assets/images/` are WebP or small PNG/JPG. Keep new images under about 150 KB (WebP for photos and illustrations, SVG for icons) and register them in `lib/public/app_images.dart`.
- Keep only the Manrope weights in use (400, 500, 600, 700, 800) in `pubspec.yaml`. Use Material icons through `Icon(Icons.x)` / `AppIcons` constants only: a dynamic `IconData(...)` disables icon font tree-shaking (the Material font is now cut from 1.6 MB to about 24 KB).

Release signing: the release build is signed with the debug key until `android/key.properties` exists, so `flutter run --release` works on any machine. For store builds:

```
keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

then create `android/key.properties` (already gitignored, like `*.jks`):

```
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=upload-keystore.jks
```

`storeFile` is resolved relative to `android/`. Back up the keystore and passwords somewhere safe: losing them means you cannot update the app on Google Play (unless Play App Signing is enabled and you reset the upload key). iOS release builds need a Mac (see Platforms).

Profiling:

1. `flutter run --profile` on a real device (debug mode timings are not meaningful; emulators are misleading for GPU work).
2. Open DevTools (`dart devtools` or the link printed by the run command): Performance tab for jank frames and the frame chart, CPU Profiler for hot methods, Memory for leaks and image cache size, Network for slow calls. Enable "Track widget rebuilds" to find widgets that rebuild too often.
3. `flutter build apk --analyze-size --target-platform android-arm64` then `dart devtools --appSizeBase=<json path printed>` to see what makes up the app size.
4. Impeller is the default renderer on Android and iOS, so there is no shader compilation jank and no SkSL shader warm-up step; do not pass `--bundle-sksl-path`.

Static analysis: `analysis_options.yaml` enables performance lints (const constructors and literals, `use_decorated_box`, `sized_box_for_whitespace`, `avoid_unnecessary_containers`, `unnecessary_lambdas`, `prefer_final_locals`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `avoid_print`). `dart fix --apply` fixes most findings automatically; `flutter analyze` must stay at zero issues.

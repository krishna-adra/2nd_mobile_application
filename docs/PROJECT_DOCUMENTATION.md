# 2nd Careers Flutter App: Project Documentation

Mobile app for the 2nd Careers job portal (retired and experienced professionals). One app serves two roles, **professional** and **employer**. It mirrors the Next.js web app: the web app is the source of truth for behaviour, and endpoint names, validation messages and payment flows are ported from it.

- Package: `second_careers` v1.0.0+1, Dart SDK `^3.13.4`
- Platforms: Android and iOS only (iOS project is set up but has not been built on a Mac yet)
- Android id `com.secondcareers.second_careers`; iOS bundle id `com.secondcareers.secondcareers`

---

## 1. Framework and architecture

| Concern | Choice |
|---|---|
| Framework | Flutter (Material 3, `uses-material-design`), Dart |
| State management | `provider` with `ChangeNotifier` stores (no Bloc, Riverpod or GetX) |
| Networking | `package:http` through one `ApiClient` (no Dio) |
| Navigation | Flutter named routes (`onGenerateRoute`) plus an `AuthGuard` wrapper |
| Secure storage | `flutter_secure_storage` (Keychain / Keystore) for tokens |
| Config | `.env` via `flutter_dotenv`, then `--dart-define`, then built-in default |
| Offline dev | `USE_MOCK=true` serves JSON fixtures from `assets/mock/` |

Layering (data flows top to bottom):

```
Screen / widget  ->  Store (ChangeNotifier)  ->  Service  ->  ApiClient  ->  Backend
     (app/, components/)   (store/)           (services/)   (services/api/)
                                   models/ (fromJson), validate/, json/ (static UI data)
```

- A screen reads and watches a store (`context.watch` / `context.read` / `Selector`).
- A store holds the state (loading, error, data) and calls a service.
- A service knows endpoint paths and maps JSON to models.
- `ApiClient` is the only code that talks HTTP.

---

## 2. Project structure

```
lib/
  main.dart            startup: config, storage, ApiClient, providers, deep links
  config/              AppConfig (env settings), cdn_url, founders_media
  app/                 screens by feature + route tables, guard, provider lists
    auth/              splash, onboarding, login, signup steps, forgot/reset password
    common/            app_routes, app_providers, auth_guard, role_routes,
                       session_scoped, offline screens, not-found
    professional/      home, jobs, learn, agents (Navi, Job Scout), profile,
                       notifications, community, pricing, help, shell (bottom tabs)
    employer/          home, post_job, applicants, pool, profile, pricing (checkout
                       and payment screens), notifications, help, auth, shell
  components/          reusable widgets grouped by feature (common, auth, professional, employer)
  services/
    api/               api_client, api_endpoints, employer_endpoints, api_response,
                       api_exception, mock_fixtures, multipart_files
    auth/              auth_service
    common/            deep links, downloads, permissions, places, notification permission
    professional/      one service per domain (jobs, profile, learning, scout, pricing ...)
    employer/          home, pool, applicants, post_job, pricing, profile, signup, outreach
  store/               ChangeNotifier stores: common/ professional/ employer/
  models/              typed models with fromJson: common/ professional/ employer/
  json/                loaders for static UI data in assets/json
  validate/            form validators using the web's messages
  utils/               token/role/flag storage, hashing, url_crypto (AES port), toast,
                       external_link, share_link, file pickers, payment helpers
  stylesheet/          AppColors, AppText, AppSpacing, AppRadius, AppShadows, AppTheme
  public/              AppIcons, AppImages, AppSvgs registries (no raw asset paths)
assets/
  json/                static UI data (jobs, auth, tour, pricing ...), employer/ subfolder
  mock/                API response fixtures for mock mode, employer/ subfolder
  images/ icons/ fonts/Manrope/
test/                  ~190 files: stores, requests, screens, perf, deep links, payments
docs/deep-links.md     App Links / Universal Links setup
tool/gen_brand_assets.py
android/ ios/
```

Conventions: tokens only (no raw colors), icons via `AppIcons`, images via `AppImages`, endpoints via `ApiEndpoints` / `EmployerEndpoints` (never raw strings), one widget per file, tokens only in secure storage.

### Feature ownership files (employer side)

Each employer area (`home`, `post_job`, `applicants`, `pool`, `profile`, `pricing`, `help`, `notifications`, `auth`) owns exactly two files so teams do not collide:

- `employer_<area>_routes.dart`: a switch of route name to screen
- `employer_<area>_providers.dart`: the list of providers (stores) for that area

They are collected by `employer_route_registry.dart` and `employer_provider_registry.dart`.

---

## 3. App startup (`lib/main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()`, image cache capped at 200 entries / 100 MB, portrait only.
2. In parallel: `AppConfig.load()` (reads `.env`), `AuthJson.load()`, `TourJson.load()`, read the stored role and access token.
3. Create `ApiClient(tokens)` with `role` set from storage.
4. Build the deep link service (`app_links`) bound to a global `navigatorKey`.
5. `runApp(MultiProvider(providers: buildAppProviders(...), child: SecondCareersApp(...)))`.
6. After the first frame: start deep links and handle a download-notification tap that launched the app.

`SecondCareersApp` (`lib/app/app.dart`) defines the theme and the named-route table. Auth routes are public; every other route is wrapped in `AuthGuard`.

---

## 4. State management

### 4.1 Pattern

`provider` + `ChangeNotifier`. About 50 stores live in `lib/store/`, one per screen or feature, for example `JobsStore`, `ProfileStore`, `ScoutStore`, `NotificationsStore`, `EmployerPoolStore`, `PostJobStore`, `EmployerPaymentStore`.

Typical store shape:

```dart
class NotificationsStore extends ChangeNotifier {
  NotificationsStore(this._service);
  final NotificationsService _service;

  List<NotificationItem> _items = const [];
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _request = 0;                       // request token (see below)

  Future<void> load() async {
    final token = ++_request;
    _loading = true; _error = null; _offline = false;
    notifyListeners();
    try {
      final items = await _service.fetch();
      if (token != _request) return;      // a newer call superseded this one
      _items = items;
    } on ApiException catch (e) {
      if (token == _request) _error = e.message;
    } on Object catch (e) {
      if (!isNetworkError(e)) rethrow;
      if (token == _request) _offline = true;
    } finally {
      if (token == _request) { _loading = false; notifyListeners(); }
    }
  }
}
```

Every store follows the same rules:

- Exposes read-only getters and flags (`isLoading`, `error`, `isOffline`).
- A **request counter** discards stale responses when calls overlap.
- Catches `ApiException` (server message) and network errors (shows the offline view).
- `reset()` clears data on sign-out.

### 4.2 How providers are wired

`lib/app/common/app_providers.dart` (`buildAppProviders`) assembles everything once in `main`:

- Global: `ApiClient`, `RoleStore`, `SessionStore`, `SignupStore`, `UserStore`, `NavStore`
- Per feature lists: `jobsProviders`, `learnProviders`, `agentsProviders`, `homeProviders`, `shellProviders`, `profileProviders`, `employerProviders`

### 4.3 Session-scoped stores

`sessionScoped<T>(build)` (`lib/app/common/session_scoped.dart`) is a `ChangeNotifierProxyProvider<SessionStore, T>`. `SessionStore.epoch` increases on every sign-out, and a session-scoped store is rebuilt from scratch when it changes. One user's data can never show for the next user on the same device.

### 4.4 Role and session

- `RoleStore` holds `professional` or `employer` (persisted in secure storage, default professional). Setting it also sets `ApiClient.role`.
- `SessionStore` handles login, logout, the "redirect after login" route and the email-verification resend token. The backend's `user_role` in the `/login` response decides the role (`employer`, `employer_sub_admin` and `recruiter` all map to employer).
- `AuthGuard` (web `ProfAuth` equivalent): no token means remember the wanted route and go to login; the wrong role for a route means replace with that role's home.

### 4.5 Local UI state

Small widgets use `StatefulWidget` and `setState`. Per-item busy flags use keyed sets inside stores (for example `ProfileStore.isBusy` with `ProfileBusyKeys`).

---

## 5. How endpoints are triggered

### 5.1 Call chain

```
Button tap / screen init
   -> store.method()                      sets loading, notifyListeners()
      -> XService.method()                builds payload, picks endpoint constant
         -> ApiClient.get/post/postForm   adds headers, timeout, retry, parse
            -> backend  { error_code, data, message }
         <- ApiResponse.requireData()     throws ApiException on error
      <- model.fromJson(...)
   <- store updates state, notifyListeners()
UI rebuilds via context.watch / Selector / Consumer
```

### 5.2 `ApiClient` (`lib/services/api/api_client.dart`)

Equivalent of the web's axios service.

| Feature | Behaviour |
|---|---|
| Methods | `get`, `post` (JSON), `postForm` (multipart, for files) |
| Base URL | `AppConfig.apiBaseUrl` (`API_BASE_URL`) |
| Headers | `Authorization: Bearer <token>` and `x-role: professional/employer`; token chosen by role |
| Timeouts | 15 s connect, 30 s normal, 120 s uploads |
| Envelope | Unwraps `{ error_code, data, message }` into `ApiResponse`; `requireData()` throws `ApiException` |
| Token refresh | On 401 with "Token expired" / "Invalid Token", calls `/renewal_access_token` once (concurrent expiries share one renewal), saves the new token, retries the request |
| Session end | On "Session has expired" / "Unauthorized User", emits `sessionExpired`; the app signs out and goes to login |
| Network errors | `SocketException`, `TimeoutException`, `ClientException` become `ApiException(kNetworkErrorMessage)`; stores show the offline view |
| GET sharing | Identical read-only GETs in flight share one future (allow-list `_shareableGets`) |
| Big responses | Bodies of 64 KB or more are JSON-decoded on a background isolate |
| Mock mode | `USE_MOCK=true` returns `assets/mock/<endpoint>.json` (employer: `assets/mock/employer/` first) |

### 5.3 Endpoint registry

`ApiEndpoints` (72 paths) and `EmployerEndpoints` (54 paths) list every backend path, mirroring the web app's `services/` folder. Examples: `/login`, `/renewal_access_token`, `/professional_updated_home`, `/create_new_checkout_session`, `/get_checkout_status`, `/update_checkout_status`.

### 5.4 Triggers in practice

- **Screen open:** the tab or screen calls `store.load()` in `initState` or a post-frame callback. Bottom-tab bodies are lazy: a tab loads on its first visit.
- **Pull to refresh:** calls `store.refresh()`, which keeps the old list on screen and shows `refreshError` if it fails.
- **User action:** apply, save, filter, search and similar call a store method, with debouncing for search fields.
- **Pagination:** infinite scroll (pool, applicants) asks the store for the next page.
- **Polling:** only the payment verification (see 7.3).
- **Deep links:** `DeepLinkService` resolves a link, then pushes the target route.

---

## 6. Packages (`pubspec.yaml`)

| Package | Used for |
|---|---|
| `provider` | State management and dependency injection |
| `http` | All API calls and file downloads |
| `flutter_secure_storage` | Access tokens, role flag, tour flags (Keychain / Keystore) |
| `flutter_dotenv` | Loads `.env` settings |
| `crypto`, `encrypt` | Hashing and AES-256-CBC port of the web's `encryptData` for ids in shared links (`utils/url_crypto.dart`) |
| `app_links` | Android App Links, iOS Universal Links, `secondcareers://` scheme |
| `webview_flutter`, `webview_flutter_android` | In-app payment page |
| `url_launcher` | Open links, UPI/wallet apps, mail, phone |
| `share_plus` | Share links and downloaded files |
| `permission_handler` | Runtime permissions (camera, photos, storage, notifications) |
| `device_info_plus` | Android API level, to choose the right storage/photos permission |
| `flutter_local_notifications` | Local "Downloads" notifications (progress, complete) |
| `image_picker`, `file_picker` | Camera, gallery and document selection (always behind `PermissionGate`) |
| `pdfx` | In-app PDF viewing (resumes) |
| `excel` | Generates the Job Scout `.xlsx` download |
| `youtube_player_iframe`, `video_player` | On-demand video playback |
| `flutter_svg` | SVG icons |
| `intl` | Dates and number formatting |
| `tutorial_coach_mark` | Guided product tours |

Dev: `flutter_test`, `flutter_lints`, plus platform-interface packages used by test fakes.

**Not present:** `firebase_core`, `firebase_messaging`, `razorpay_flutter`, `flutter_stripe`, `dio`, `get_it`, `go_router`. Push and payments are described honestly in sections 7 and 8.

---

## 7. Payment gateway

### 7.1 Current design: hosted checkout inside a WebView

The app uses **no native payment SDK**. Both gateways run as hosted pages, exactly as on the web, so the backend and gateway rules stay in one place.

| Gateway | Used when | What the backend returns | What the app opens |
|---|---|---|---|
| **Stripe** | Non-India users | hosted checkout `url` | that `url` in the WebView |
| **Razorpay** | Paid plan, Indian users (subscription) | subscription `id` | a small generated HTML page that loads Razorpay `checkout.js` (needs `RAZORPAY_KEY_ID`, base `SITE_URL`) |
| **Express** order | Express plan | `url` | that `url` in the WebView |

The gateway choice is made in the stores (for example `EventDetailStore` picks `razorpay` or `stripe` by `isIndian`).

### 7.2 Employer subscription flow

```
EmployerPricingScreen            plan matrix from /get_checkout_status
  -> EmployerCheckoutScreen       billing details from /get_checkout_user
     -> POST /create_new_checkout_session   (same payload as the web)
        -> EmployerCheckoutHandoff (url or razorpay id)
           -> openEmployerPayment -> PaymentWebViewScreen
                 WebView navigation goes through decidePaymentNavigation():
                   - /checkout_success?...  -> close WebView, PaymentSuccessScreen
                   - /checkout_failure?...  -> close WebView, PaymentFailureScreen
                   - upi:, gpay:, phonepe:, paytm:, intent://, tel:, mailto: -> other app (url_launcher)
                   - anything else unknown -> blocked
```

Key points:

- The web sends no `success_url` or `cancel_url`; the backend decides them. The WebView intercepts the web's `/checkout_success` and `/checkout_failure` paths (`PaymentReturn.tryParse`, on any host except stripe.com and razorpay.com) and never loads them.
- `PaymentWebSession` (`utils/payment_web_session.dart`) holds the WebView logic (progress, host with lock icon, error with Retry, "Open in browser") behind a `PaymentWebController` interface so it is testable.
- `payment_url_policy.dart` holds the allow-list of external schemes (UPI and wallet apps).

### 7.3 Verification after payment (`EmployerPaymentStore`)

The redirect alone is never trusted as proof of payment.

1. On success, `POST /update_checkout_status` with `user_id`, `session_id` and `flag: success`.
2. Poll `POST /get_checkout_status` with growing delays until the plan is live and matches the purchased plan:
   - Stripe: 2 s, 3 s, 5 s (about 10 s)
   - Razorpay: 3, 5, 8, 13, 20, 21 s (about 70 s, subscriptions are slower)
3. States: `idle`, `verifying`, `paid` (refresh plan and account), `pending` ("Payment pending"), `failed` (shows the backend's message).
4. On failure, `reportFailure` sends `flag: failure` and shows the backend message or the gateway `reason`.

Cancel: `/new_cancel_subscription` (Indian users POST their email, others GET).

### 7.4 Professional payments (events and training)

`BookPayScreen` and `EventDetailStore` call `/create_new_checkout_session`. `payment_handoff_sheet.dart` currently opens the hosted checkout URL in the external browser, with a "Copy link" fallback. The employer WebView flow in 7.2 is the more complete implementation; moving the professional flow onto `PaymentWebViewScreen` would give one consistent experience (recommended follow-up).

### 7.5 Configuration and security

| Key | Purpose |
|---|---|
| `RAZORPAY_KEY_ID` | Public key id; empty disables in-app Razorpay |
| `SITE_URL` | Web origin, base URL for the Razorpay page |
| `API_BASE_URL` | Backend that creates sessions |

- Only the **public** Razorpay key id is in the app. Secret keys and webhook secrets stay on the backend. `.env` is bundled in the binary, so never put server secrets in it.
- The backend webhook is the real source of truth; the app polls the status endpoint to learn the result.

### 7.6 Tests

`test/employer/payment_store_test.dart`, `payment_screens_test.dart`, `payment_url_policy_test.dart`, `employer_checkout_store_test.dart`, `employer_pricing_test.dart`.

---

## 8. Push notifications

### 8.1 Current state (what exists today)

- **Permission only.** `NotificationPermissionService` wraps `permission_handler` for `POST_NOTIFICATIONS` (Android 13+) and iOS. `NotificationPermissionStore` and `NotificationPrompt` show a sheet once after the first Home load (after the guided tour) and offer "Open settings" if permanently denied.
- **Local notifications** via `flutter_local_notifications`, used only for downloads ("Preparing...", "Download complete", "Download failed") in the "Downloads" channel.
- **In-app notification list** (bell icon): `NotificationsStore` calls the notifications endpoint (`/professional_notifications`, employer equivalent) when the screen is opened; the unread badge is kept in `UserStore`.
- **No push delivery.** There is no Firebase project and no device token. The README lists "real push delivery" as a known gap.

### 8.2 Planned implementation (Firebase Cloud Messaging)

This is a proposal; none of it is built yet.

**Why FCM:** one service for Android and iOS (iOS goes through APNs behind FCM).

**Packages to add:** `firebase_core`, `firebase_messaging` (keep `flutter_local_notifications` for foreground display).

**One-time setup (needs the team):**

1. Create a Firebase project; add the Android app `com.secondcareers.second_careers` and the iOS app `com.secondcareers.secondcareers`.
2. Android: add `google-services.json` to `android/app/`, apply the `com.google.gms.google-services` Gradle plugin.
3. iOS (on a Mac): add `GoogleService-Info.plist`, enable the Push Notifications and Background Modes (Remote notifications) capabilities, upload the APNs auth key (.p8) in Firebase.
4. Backend: store device tokens and send through the FCM HTTP v1 API (service-account credentials stay on the server).

**App flow:**

```
Login success
  -> NotificationPermissionService.request()           (already built)
  -> FirebaseMessaging.instance.getToken()
  -> POST token + platform + role to backend            (new endpoint, to be agreed)
  -> onTokenRefresh -> POST the new token
Logout
  -> POST "remove token" to backend, delete local token (so the next user does not get this user's pushes)
```

**Message handling (a new `PushService`, provided like the other services):**

| App state | What happens |
|---|---|
| Foreground | `FirebaseMessaging.onMessage` -> show a local notification (FCM does not show one by itself on Android) and refresh `NotificationsStore` / unread badge |
| Background | System shows the notification; tap fires `onMessageOpenedApp` |
| Terminated | `FirebaseMessaging.instance.getInitialMessage()` read at startup in `main.dart` (same place a download-notification cold start is handled) |

A top-level `@pragma('vm:entry-point')` background handler is required for data messages.

**Routing on tap:** include a route and id in the message `data` payload and reuse the deep link machinery (`DeepLinkTarget`, `DeepLinkService`), so a push opens the same screens as a shared link. Signed-out users get the existing "keep the link, log in, then continue" behaviour; a push for the other role shows the existing "wrong role" message.

**Suggested payload:**

```json
{ "notification": { "title": "New job match", "body": "..." },
  "data": { "type": "job", "job_id": "123", "route": "/professional/jobs/all_jobs/<enc>" } }
```

**Notification types to support:**

- Professional: new job recommendation, application status change, event reminder, payment/plan updates.
- Employer: new applicant, applicant reply to an invite, plan expiry, payment result.

**Android channels:** create separate channels (`job_alerts`, `application_updates`, `downloads` already exists) so users can mute them individually. Set the default notification icon in the manifest.

**Testing:** keep stores testable by hiding Firebase behind a `PushService` interface (fake in `test/support/`, like `fake_permissions.dart`). Test on a real device; iOS pushes do not work on the simulator for APNs tokens in many setups.

---

## 9. Other cross-cutting features

- **Deep links** (`docs/deep-links.md`): web share links open in the app; ids are decrypted with `CRYPTO_SECRET_KEY`; the web must host `assetlinks.json` and `apple-app-site-association`.
- **Permissions:** `PermissionGate.ensure(context, AppPermission.x)` is the single entry. Explainer sheet, OS dialog, settings sheet, and auto-continue on resume. `test/pick_entry_points_test.dart` enforces that no code calls `FilePicker` / `ImagePicker` directly.
- **Downloads:** `DownloadService` with MediaStore on Android 10+, share sheet on iOS, progress notification, Retry snackbar.
- **Location autocomplete:** Google Places REST (`places_service.dart`), with a free Photon fallback when no key is set.
- **Guided tours:** `tutorial_coach_mark`, steps from `assets/json/tour.json`, per-account flags in secure storage.
- **Offline handling:** network failures become `isOffline` in stores and show `OfflineView`.
- **Theme:** Manrope font, design tokens in `stylesheet/`.

## 10. Configuration reference (`.env`)

Resolution order: `.env`, then `--dart-define`, then default. `.env` is gitignored and bundled as an asset.

`USE_MOCK`, `API_BASE_URL`, `CDN_BASE_URL`, `SITE_URL`, `SHARE_BASE_URL`, `DISCOURSE_URL`, `SUPPORT_EMAIL`, `TERMS_URL`, `PRIVACY_URL`, `GOOGLE_PLACES_KEY`, `GOOGLE_PLACES_ANDROID_KEY`, `GOOGLE_PLACES_ANDROID_CERT`, `PLACES_REFERER`, `RAZORPAY_KEY_ID`, `CRYPTO_SECRET_KEY`, `EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS`.

Everything in `.env` ships inside the APK, so treat these values as public.

## 11. Running, testing, releasing

```
flutter pub get          # .env must exist in the project root
flutter run              # USE_MOCK=true for offline fixtures
flutter test             # unit, widget, request-shape and perf tests
flutter analyze
```

Release: Android through Gradle (set the production `DEEP_LINK_HOST` or `SHARE_BASE_URL` first); iOS on a Mac (Xcode, set the Team, enable Associated Domains, `pod install`, Archive).

## 12. Known gaps

Social sign-in, intro-video upload, Vimeo in-app playback, **push delivery (no Firebase yet)**, first iOS build and signing, event link sharing, employer Navi screen, and some employer tabs and sheets listed in the design boards.

# 2nd Careers Mobile App: Technical Approach

A proposal for building the 2nd Careers mobile app for Android and iOS, covering the platform, architecture, data handling, payments and push notifications.

---

## 1. Overview

2nd Careers connects retired and experienced professionals with employers. We will build a single mobile app that serves both audiences:

- **Professionals:** discover and apply for jobs, build a profile, learn through events and videos, and get AI-assisted job search (Navi and Job Scout).
- **Employers:** post jobs, review applicants, search the talent pool, manage plans and payments.

The app will follow the behaviour of the existing 2nd Careers web platform, so both channels share the same backend, accounts and business rules.

---

## 2. Technology choices

| Area | Choice | Why |
|---|---|---|
| Framework | **Flutter (Dart)** | One codebase for Android and iOS, native performance, consistent UI |
| State management | **Provider (ChangeNotifier)** | Simple, official-recommended, easy to test and maintain |
| Networking | **Dart `http`** with one central API client | Single place for auth, errors, retries |
| Secure storage | **flutter_secure_storage** | Tokens kept in Android Keystore and iOS Keychain |
| Configuration | **`.env` files** per environment | Dev, staging and production without code changes |
| Payments | **Stripe and Razorpay** (hosted checkout) | Global cards plus India UPI and subscriptions |
| Push notifications | **Firebase Cloud Messaging** | One service for Android and iOS |
| Deep links | **Android App Links, iOS Universal Links** | Shared job links open straight in the app |

---

## 3. Architecture

The app will use a layered structure, with each layer having one responsibility:

```
UI (screens and widgets)
        |
State stores (Provider / ChangeNotifier)
        |
Services (one per business domain)
        |
API client (HTTP, auth, error handling)
        |
2nd Careers backend
```

### Code organisation

```
lib/
  app/          screens grouped by feature, route tables, auth guard
  components/   reusable UI widgets
  services/     API client and one service per domain
  store/        state stores
  models/       typed data models
  validate/     form validation (same messages as the web)
  utils/        storage, sharing, file handling, payment helpers
  stylesheet/   colours, typography, spacing (design tokens)
```

Features will be split into `professional/`, `employer/` and `common/` areas, so teams can work in parallel without touching the same files.

---

## 4. State management

We will use **Provider with ChangeNotifier stores**, one store per feature (jobs, profile, notifications, applicants, pricing and so on).

How it works:

1. A screen asks its store to load data and listens to it.
2. The store sets a loading state and calls a service.
3. The result, an error or an offline state is saved in the store.
4. The screen rebuilds automatically.

Built-in safeguards:

- **Stale response protection:** if a user triggers two requests quickly, only the latest result is used.
- **Loading, empty, error and offline states** on every data screen.
- **Session-scoped stores:** on sign-out all user data is discarded, so the next user on the device never sees it.
- **Role awareness:** one login, the backend role (professional or employer) decides the experience and which screens are accessible.
- **Route guard:** unauthenticated users are sent to login and returned to their intended page afterwards.

---

## 5. API integration and endpoint handling

All backend communication will go through **one API client**, which will:

- Add the user's token and role to every request.
- Apply timeouts (normal calls and longer ones for file uploads).
- **Renew expired tokens automatically** and retry the request once.
- **Sign the user out** cleanly when the session ends.
- Convert network failures into a friendly offline screen.
- Handle the backend's standard response format in one place.
- Share identical simultaneous read requests, and decode large responses off the main thread to keep scrolling smooth.

Endpoints will be kept in a single registry, never scattered as text in screens. Each business area (jobs, profile, learning, pricing, and so on) will have its own service, and each service maps responses into typed models.

**Request triggers:**

| Trigger | Example |
|---|---|
| Screen opens | Tabs load their data on first visit |
| Pull to refresh | Existing data stays visible while refreshing |
| User action | Apply, save job, filter, search (search is debounced) |
| Scrolling | Infinite scroll for job lists, applicants, talent pool |
| Deep link | A shared job link loads that job |

**Development without a backend:** a mock mode will serve sample JSON, so UI work and demos can run offline.

---

## 6. Security

Security will be built into every layer: how users sign in, how data is stored on the device, how it travels, and how payments and files are handled.

### 6.1 Authentication and session security

| Control | How it works |
|---|---|
| Token-based sign-in | The backend issues an access token; every request carries it as a Bearer token. No password is stored on the device. |
| Automatic token renewal | If a token expires, the app renews it once and retries the request. Several simultaneous expiries share one renewal, so the user is not logged out by a race. |
| Forced sign-out | If the server reports the session as expired or unauthorised, the app signs the user out immediately and returns to login. |
| Role separation | Employer and professional tokens are stored under separate keys and sent with a role header, so one role's session can never overwrite or act as the other. |
| Route protection | Every screen after login sits behind an auth guard. Signed-out users are redirected to login, and users opening a page for the wrong role are redirected to their own home. |
| Email verification | Accounts must be verified by email before access, with a resend option. |
| Strong passwords | A live checklist enforces the web rules: at least 8 characters, upper and lower case, a number and a symbol. Password fields are masked. |
| Clean logout | Sign-out clears all stored tokens and discards all in-memory user data. |

### 6.2 Data protection on the device

- **Secure storage:** access tokens, role and account flags are kept only in the Android Keystore and iOS Keychain (`flutter_secure_storage`), never in plain preferences or files.
- **Session-scoped data:** all user data held in app state is rebuilt on sign-out, so the next person using the device never sees the previous user's information.
- **No sensitive data in logs:** the app does not print tokens, passwords or personal data to logs.
- **Release build hardening (Android):** release builds are non-debuggable, with code shrinking, obfuscation-style optimisation (R8) and resource shrinking enabled, and are signed with the company release key.
- **Private file sharing:** downloaded files are opened through a restricted file provider limited to the Download folder.

### 6.3 Data in transit

- All traffic goes to the backend over **HTTPS**.
- **One network gateway:** all API calls pass through a single client, so authentication, timeouts and error handling are applied uniformly and cannot be skipped by an individual screen.
- **Credentials stay on our servers:** when a file is downloaded, the authentication header is sent only to our own API host, never to a third-party host or a redirect target on another domain.
- **Safe link opening:** the app opens only `http`, `https`, `mailto` and `tel` links, validated before launching.
- **Encrypted share links:** record ids inside shared links (jobs, profiles, events) are encrypted with AES-256-CBC, matching the web platform, so internal ids are not exposed in URLs. Invalid or tampered links show a safe "link not valid" message instead of opening anything.

### 6.4 Payment security

- Card and bank details are entered only on **Stripe's and Razorpay's own hosted pages**. They never pass through or get stored by our app or servers, which keeps PCI-DSS scope with the payment providers.
- Only the **public** Razorpay key id is in the app. Secret keys and webhook secrets stay on the backend.
- The payment page can open only an **allow-list of payment apps** (UPI apps such as Google Pay, PhonePe, Paytm, BHIM, plus phone and mail links). Any other scheme is blocked.
- The app **never trusts the redirect alone**. After returning from the gateway, it reports the result to the backend and confirms the plan is active before showing success. The server-side webhook remains the final authority.
- The payment screen shows the page host with a lock icon and offers "Open in browser", so users can see where they are paying.

### 6.5 Permissions and privacy

- Runtime permissions (camera, photos, storage, notifications) are requested **only when the feature is used**, after a short explanation of why.
- The app asks only for what each Android and iOS version requires. For example, Android 13 and later need no storage permission for documents, and downloads use the system MediaStore.
- If a user declines, the app respects the choice, offers a path to the settings, and continues the action automatically if permission is later granted.
- Automated tests ensure that photo and file pickers can be reached only through the permission check.
- Terms and privacy policy links are available in the app.

### 6.6 Input and file safety

- All forms are validated on the device using the same rules and messages as the web, before data is sent. The backend still validates independently.
- Uploads (resumes, photos, attachments) are checked for allowed type and size before sending.
- Rich text from the backend is converted through a controlled HTML codec rather than rendered as raw web content.

### 6.7 Configuration and secrets

- Settings come from per-environment `.env` files kept out of source control.
- Values that ship in the app are treated as public by design (public payment key, map key). Map keys will be restricted in Google Cloud to the app's package and signing certificate.
- Release signing keys and passwords are stored outside the repository.

### 6.8 Additional hardening in scope

These are recommended for production and will be confirmed with the client:

- Certificate pinning for the API domain.
- Disabling Android cloud backup of app data.
- Optional biometric or PIN lock for the employer side.
- Root and jailbreak detection for high-risk actions.
- Dependency vulnerability scanning in the release pipeline.
- A third-party penetration test before public launch.

---

## 7. Payment gateway

### Approach

We will integrate **Stripe** (international cards) and **Razorpay** (India: UPI, cards, wallets, subscriptions) using their **hosted checkout pages inside an in-app secure WebView**.

Benefits:

- Card data never touches our app, which keeps PCI scope low.
- The mobile app uses the same payment logic as the website, so pricing and rules stay consistent.
- Fewer native SDKs to maintain, and faster updates.

### Gateway selection

| User | Gateway |
|---|---|
| Outside India | Stripe |
| India (paid plans, subscriptions) | Razorpay |

### Payment flow

```
1. User picks a plan or event
2. App sends billing details to the backend (create checkout session)
3. Backend creates the order and returns a checkout link (Stripe)
   or a subscription id (Razorpay)
4. App opens the secure payment page in an in-app WebView
5. User pays (card, UPI, wallet, net banking)
6. UPI apps (Google Pay, PhonePe, Paytm, BHIM) open directly when chosen
7. Gateway redirects to the success or failure page
8. App closes the WebView and shows the result screen
9. App confirms the result with the backend and checks the plan status
10. Plan is activated and the account refreshed
```

### Payment safety

- **The redirect is not treated as proof of payment.** After returning, the app confirms with the backend and checks the plan status with increasing delays (about 10 seconds for Stripe, about 70 seconds for Razorpay subscriptions).
- If confirmation is slow, the user sees a clear **"Payment pending"** state rather than a false failure.
- Failures show the gateway's reason, with a retry option.
- Payment pages can only open approved payment apps and links.
- The server-side webhook remains the final authority for activating plans.

### Subscription management

Plan comparison, upgrade, billing details and cancellation will all be available in the app. Plan limits (for example job posts) will be enforced with the same rules as the web.

### What we need from the client

- Stripe and Razorpay accounts (live and test).
- Razorpay public key id (the secret key stays on the server).
- Confirmation of the plans, prices and currencies for each region.

---

## 8. Push notifications

### Approach

We will use **Firebase Cloud Messaging (FCM)**, which delivers to Android directly and to iOS through Apple Push Notification service (APNs).

### Notification types

| Audience | Examples |
|---|---|
| Professionals | New job matches, application status updates, event reminders, plan and payment updates |
| Employers | New applicants, replies to invitations, plan expiry, payment results |

### Flow

```
1. User signs in
2. App asks permission (with a short explanation of the benefit)
3. App receives a device token from Firebase
4. App registers the token with the backend (with platform and role)
5. Backend sends a message through FCM when an event happens
6. User receives the notification
7. Tapping opens the exact screen (job, applicant, event, plan page)
8. On sign-out the token is removed so another user never receives it
```

### Behaviour by app state

| App state | Behaviour |
|---|---|
| Open (foreground) | In-app banner, and the bell badge and notification list update instantly |
| Background | System notification; tap opens the target screen |
| Closed | System notification; tap launches the app on the target screen |

### Details

- **Tap navigation** reuses the deep link system, so a notification opens the same screen as a shared link. If the user is signed out, the app asks them to log in first and then continues to the target. Role mismatches are handled with a clear message.
- **Notification channels** on Android (job alerts, application updates, billing) let users control each type.
- **Permission handling** covers Android 13+ and iOS, with a path to the system settings if the user previously declined.
- **In-app notification centre** with unread badge and swipe actions complements push.

### Setup required

| Item | Owner |
|---|---|
| Firebase project and app registration (Android and iOS) | Client / Dev |
| Apple Developer account and APNs key | Client |
| Backend endpoint to store device tokens | Backend |
| Backend trigger to send FCM messages on events | Backend |

---

## 9. Key capabilities

- **Authentication:** email and password, forgot and reset password, email verification, multi-step signup, role-based routing.
- **Professional:** home dashboard, job search with filters, apply and save, recommendations, profile builder (experience, education, skills, resume upload), events and on-demand learning, Navi and Job Scout assistants with Excel export, community link, help videos.
- **Employer:** dashboard, job posting with drafts, applicant tracking and best-fit candidates, talent pool search and invitations, company profile, plans and checkout.
- **Sharing and deep links:** shared job and profile links open directly in the app.
- **Files:** resume upload, photo capture, in-app PDF viewing, downloads with progress notifications.
- **Location search:** Google Places autocomplete.
- **Guided tours:** first-time walkthroughs for new users.
- **Offline-friendly:** clear offline screens with retry.

---

## 10. Quality and testing

- Automated tests for stores, services, forms, payment logic and screens.
- Tests that verify request formats match the web platform.
- Performance tests for list scrolling and rebuild counts.
- Manual testing on a range of real Android and iOS devices before each release.
- Static analysis (`flutter analyze`) on every change.

---

## 11. Environments and release

| Environment | Purpose |
|---|---|
| Development | Developer testing, mock mode available |
| Staging | Client review and UAT, test payments |
| Production | Live users, live payments |

Settings are changed through configuration, not code. Releases will be built as signed Android App Bundles for Google Play and as archives through Xcode for the App Store (TestFlight for early review).

---

## 12. Delivery plan

| Phase | Scope |
|---|---|
| 1. Foundation | Project setup, design system, API client, authentication, role routing |
| 2. Professional core | Home, jobs, profile, applications, notifications list |
| 3. Employer core | Dashboard, job posting, applicants, talent pool |
| 4. Payments | Plans, checkout (Stripe and Razorpay), verification, subscription management |
| 5. Engagement | Push notifications, deep links, learning content, Navi and Job Scout |
| 6. Hardening | Testing, performance, accessibility, store submission |

Timelines will be confirmed after scope sign-off.

---

## 13. Dependencies and assumptions

- Backend APIs stay shared with the web platform; any new endpoints (such as device token registration) are delivered by the backend team.
- The client provides the Apple Developer, Google Play, Firebase, Stripe and Razorpay accounts.
- The web platform remains the source of truth for business rules and visuals.

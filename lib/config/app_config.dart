import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime configuration. Every value goes through [_read]: the bundled `.env`
/// asset first (loaded by [AppConfig.load]), then a compile-time
/// `--dart-define` of the same name, then the built-in default. Empty values
/// fall through to the next source. See README "Configuration".
///
/// Defaults point at the dev environment so a plain `flutter run` talks to the
/// real API. Set `USE_MOCK=true` to run offline on `assets/mock/` data.
abstract final class AppConfig {
  static const String envFileName = '.env';
  static const String _trueValue = 'true';

  /// Loads the `.env` asset. A missing or unreadable file is not fatal: the
  /// app falls back to `--dart-define` values and the defaults.
  static Future<void> load({String fileName = envFileName}) async {
    try {
      await dotenv.load(fileName: fileName, isOptional: true);
    } on Object catch (error) {
      if (kDebugMode)
        debugPrint('AppConfig: could not read $fileName ($error)');
    }
    if (kDebugMode && !_hasDotenv) {
      debugPrint(
        'AppConfig: $fileName is missing or empty; using --dart-define values and defaults. Create a .env file in the project root.',
      );
    }
  }

  static bool get _hasDotenv => dotenv.isInitialized && dotenv.env.isNotEmpty;

  /// The single resolver: dotenv value if non-empty, else [define] (the
  /// compile-time `String.fromEnvironment(key)`), else [fallback].
  static String _read(String key, {String define = '', String fallback = ''}) {
    final fromFile = dotenv.isInitialized ? dotenv.maybeGet(key)?.trim() : null;
    if (fromFile != null && fromFile.isNotEmpty) return fromFile;
    if (define.isNotEmpty) return define;
    return fallback;
  }

  static bool _readBool(String key, {bool define = false}) {
    final raw = _read(key).toLowerCase();
    if (raw.isEmpty) return define;
    return raw == _trueValue;
  }

  static String get apiBaseUrl => _read(
    'API_BASE_URL',
    define: const String.fromEnvironment('API_BASE_URL'),
    fallback: 'https://devapi.2ndcareers.com',
  );

  /// The Flue agent worker that runs the Resume Builder chat (web: `NEXT_PUBLIC_URL_FLUE_AGENT_URL`).
  static String get flueAgentUrl => _read(
    'FLUE_AGENT_URL',
    define: const String.fromEnvironment('FLUE_AGENT_URL'),
    fallback: 'https://2ndcareers-agents.engineering-b26.workers.dev',
  );
  static String get cdnBaseUrl => _read(
    'CDN_BASE_URL',
    define: const String.fromEnvironment('CDN_BASE_URL'),
    fallback: 'https://devcdn.2ndcareers.com/',
  );
  static String get discourseUrl => _read(
    'DISCOURSE_URL',
    define: const String.fromEnvironment('DISCOURSE_URL'),
    fallback: 'https://2ndcareers-community.discourse.group/login',
  );

  /// Support mailbox, terms and privacy pages (the web's NEXT_PUBLIC_URL_COMPANY_* values).
  static String get supportEmail => _read(
    'SUPPORT_EMAIL',
    define: const String.fromEnvironment('SUPPORT_EMAIL'),
    fallback: 'info@2ndcareers.com',
  );
  static String get termsUrl => _read(
    'TERMS_URL',
    define: const String.fromEnvironment('TERMS_URL'),
    fallback: 'https://2ndcareers.com/terms-and-conditions/',
  );
  static String get privacyUrl => _read(
    'PRIVACY_URL',
    define: const String.fromEnvironment('PRIVACY_URL'),
    fallback: 'https://2ndcareers.com/privacy-policy/',
  );

  /// Google Places key for location autocomplete; empty means plain text input.
  static String get googlePlacesKey => _read(
    'GOOGLE_PLACES_KEY',
    define: const String.fromEnvironment('GOOGLE_PLACES_KEY'),
  );

  /// Optional key restricted to the Android package + SHA-1; preferred over [googlePlacesKey] when set.
  static String get googlePlacesAndroidKey => _read(
    'GOOGLE_PLACES_ANDROID_KEY',
    define: const String.fromEnvironment('GOOGLE_PLACES_ANDROID_KEY'),
  );

  /// SHA-1 (hex, no colons) of the signing key the Android key is restricted to; sent as `X-Android-Cert`.
  static String get googlePlacesAndroidCert => _read(
    'GOOGLE_PLACES_ANDROID_CERT',
    define: const String.fromEnvironment('GOOGLE_PLACES_ANDROID_CERT'),
  );

  /// Web origin sent as `Referer` with the web key (it is HTTP-referrer restricted); empty sends none.
  static String get placesReferer => _read(
    'PLACES_REFERER',
    define: const String.fromEnvironment('PLACES_REFERER'),
  );

  /// The web app's address; the payment WebView uses it as the base of the Razorpay page.
  static String get siteUrl => _read(
    'SITE_URL',
    define: const String.fromEnvironment('SITE_URL'),
    fallback: 'https://2ndcareers.com',
  );

  /// Razorpay public key id (the web's NEXT_PUBLIC_URL_RAZORPAY_KEY_ID); empty disables in-app Razorpay checkout.
  static String get razorpayKeyId => _read(
    'RAZORPAY_KEY_ID',
    define: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );

  /// The web app's public origin (NEXT_PUBLIC_URL_SHARE_BASEURL): the host of every shared link. The Android manifest's `DEEP_LINK_HOST` is derived from the same value (android/app/build.gradle.kts).
  static String get shareBaseUrl => _read(
    'SHARE_BASE_URL',
    define: const String.fromEnvironment('SHARE_BASE_URL'),
    fallback: 'https://devapp.2ndcareers.com',
  );

  /// The web's NEXT_PUBLIC_URL_CRYPTO_SECRET_KEY, used to read ids in shared links. Empty disables id decoding.
  static String get cryptoSecretKey => _read(
    'CRYPTO_SECRET_KEY',
    define: const String.fromEnvironment('CRYPTO_SECRET_KEY'),
  );

  /// JSON list of employer user ids allowed to write the about-company text (web: `NEXT_PUBLIC_URL_EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS`).
  static String get aboutCompanyAllowedUsers => _read(
    'EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS',
    define: const String.fromEnvironment(
      'EMPLOYER_ABOUT_COMPANY_ALLOWED_USERS',
    ),
  );

  /// Custom-scheme fallback for links (`secondcareers://professional/jobs/...`).
  static const String deepLinkScheme = 'secondcareers';
  static bool get useMock =>
      _readBool('USE_MOCK', define: const bool.fromEnvironment('USE_MOCK'));
}

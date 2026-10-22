import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/config/app_config.dart';
import 'package:second_careers/config/cdn_url.dart';

void main() {
  tearDown(dotenv.clean);

  test('works with dotenv uninitialised: falls back to the default', () {
    expect(dotenv.isInitialized, isFalse);
    expect(AppConfig.apiBaseUrl, 'https://devapi.2ndcareers.com');
    expect(AppConfig.googlePlacesKey, isEmpty);
    expect(AppConfig.useMock, isFalse);
  });

  test('dotenv value wins over the default', () {
    dotenv.loadFromString(envString: 'API_BASE_URL=https://api.example.test\nSUPPORT_EMAIL=help@example.test');
    expect(AppConfig.apiBaseUrl, 'https://api.example.test');
    expect(AppConfig.supportEmail, 'help@example.test');
  });

  test('empty dotenv value falls through to the default', () {
    dotenv.loadFromString(envString: 'API_BASE_URL=\nSITE_URL=   ');
    expect(AppConfig.apiBaseUrl, 'https://devapi.2ndcareers.com');
    expect(AppConfig.siteUrl, 'https://2ndcareers.com');
  });

  test('keys missing from dotenv keep their default', () {
    dotenv.loadFromString(envString: 'TERMS_URL=https://t.example.test/');
    expect(AppConfig.termsUrl, 'https://t.example.test/');
    expect(AppConfig.privacyUrl, 'https://2ndcareers.com/privacy-policy/');
  });

  test('USE_MOCK parses true case-insensitively, anything else is false', () {
    dotenv.loadFromString(envString: 'USE_MOCK=TRUE');
    expect(AppConfig.useMock, isTrue);
    dotenv.loadFromString(envString: 'USE_MOCK=yes');
    expect(AppConfig.useMock, isFalse);
    dotenv.loadFromString(envString: 'USE_MOCK=');
    expect(AppConfig.useMock, isFalse);
  });

  test('CDN base from dotenv is joined with or without a trailing slash', () {
    dotenv.loadFromString(envString: 'CDN_BASE_URL=https://cdn.example.test');
    expect(resolveCdnUrl('a.png'), 'https://cdn.example.test/a.png');
    dotenv.loadFromString(envString: 'CDN_BASE_URL=https://cdn.example.test/');
    expect(resolveCdnUrl('/a.png'), 'https://cdn.example.test/a.png');
  });

  test('load() with a missing file does not throw', () async {
    await AppConfig.load(fileName: 'missing.env');
    expect(AppConfig.apiBaseUrl, 'https://devapi.2ndcareers.com');
  });
}

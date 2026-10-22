import 'package:flutter_test/flutter_test.dart';
import 'package:second_careers/utils/url_crypto.dart';

// Vectors produced by the web's utils/crypto (crypto-js) with the throwaway
// secret 'test-secret', not the real key.
const Map<String, Object> _vectors = {
  'BFE1ptocDp1KIPCLVigCZgr0xO2wCOyJIGcLHgEfOfN': {'job_id': 12345},
  'm8lcO7lmcRWRSlTzYiaM7Qk4AuZYk9Qzcw6zuFnrSGm': 'intro-to-ai-2026',
  '3DftKzSBUzqDtsOfJF89OK': 108577,
  '79dDeB1KBgSRfjlYBvQyNq': '108577',
};

void main() {
  final crypto = UrlCrypto('test-secret');

  test('decodes what the web encoded', () {
    _vectors.forEach((token, value) => expect(crypto.decode(token), value));
  });

  test('encodes exactly like the web', () {
    _vectors.forEach((token, value) => expect(crypto.encode(value), token));
  });

  test('round trips and rejects bad input', () {
    expect(crypto.decode(crypto.encode({'job_id': 7})), {'job_id': 7});
    expect(crypto.decode(null), isNull);
    expect(crypto.decode(''), isNull);
    expect(crypto.decode('not base62 !!'), isNull);
    expect(crypto.decode('3DftKzSBUzqDtsOfJF89OK'.replaceFirst('3', '4')), isNull);
    expect(UrlCrypto('other').decode('BFE1ptocDp1KIPCLVigCZgr0xO2wCOyJIGcLHgEfOfN'), isNull);
  });
}

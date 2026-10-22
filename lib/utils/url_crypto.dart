import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';

const String _kBase62 =
    '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
const String _kIvSuffix = ':iv';
const int _kBlockBytes = 16;
const int _kIvBytes = 16;
const int _kBase = 62;
const int _kByteBits = 8;
const int _kByteMask = 0xff;

/// Port of the web's `utils/crypto` (`encryptData` / `decryptData`): the value is
/// JSON-encoded, encrypted with AES-256-CBC (PKCS7), where key = SHA256(secret)
/// and iv = the first 16 bytes of SHA256(secret + ':iv'), and the ciphertext is
/// written as one big base-62 number. The secret is the web's
/// `NEXT_PUBLIC_URL_CRYPTO_SECRET_KEY` and comes from the `CRYPTO_SECRET_KEY`
/// define, never from source.
class UrlCrypto {
  UrlCrypto(String secret)
    : _encrypter = Encrypter(
        AES(
          Key(Uint8List.fromList(sha256.convert(utf8.encode(secret)).bytes)),
          mode: AESMode.cbc,
        ),
      ),
      _iv = IV(
        Uint8List.fromList(
          sha256
              .convert(utf8.encode('$secret$_kIvSuffix'))
              .bytes
              .sublist(0, _kIvBytes),
        ),
      );

  final Encrypter _encrypter;
  final IV _iv;

  /// Same output as the web's `encryptData(data)`.
  String encode(Object? data) {
    final cipher = _encrypter
        .encryptBytes(utf8.encode(jsonEncode(data)), iv: _iv)
        .bytes;
    return _toBase62(cipher);
  }

  /// Same as the web's `decryptData(encoded)`: the decoded JSON value, or null
  /// when the text is empty, not valid base-62, or not encrypted with this secret.
  Object? decode(String? encoded) {
    if (encoded == null || encoded.isEmpty) return null;
    try {
      final bytes = _fromBase62(encoded);
      final plain = _encrypter.decryptBytes(Encrypted(bytes), iv: _iv);
      return jsonDecode(utf8.decode(plain));
    } on Object {
      return null;
    }
  }

  static String _toBase62(Uint8List bytes) {
    var number = BigInt.zero;
    for (final byte in bytes) {
      number = (number << _kByteBits) | BigInt.from(byte);
    }
    if (number == BigInt.zero) return '0';
    final chars = <String>[];
    final base = BigInt.from(_kBase);
    while (number > BigInt.zero) {
      chars.add(_kBase62[(number % base).toInt()]);
      number ~/= base;
    }
    return chars.reversed.join();
  }

  /// Rebuilds the ciphertext bytes. A leading zero byte is lost by the number
  /// encoding, so the result is left-padded to a whole number of AES blocks.
  static Uint8List _fromBase62(String text) {
    var number = BigInt.zero;
    final base = BigInt.from(_kBase);
    for (final unit in text.codeUnits) {
      final index = _kBase62.indexOf(String.fromCharCode(unit));
      if (index < 0) throw FormatException('Invalid base62 character', text);
      number = number * base + BigInt.from(index);
    }
    final bytes = <int>[];
    while (number > BigInt.zero) {
      bytes.add((number & BigInt.from(_kByteMask)).toInt());
      number >>= _kByteBits;
    }
    final padded =
        (bytes.length + _kBlockBytes - 1) ~/ _kBlockBytes * _kBlockBytes;
    return Uint8List.fromList([
      ...List.filled(padded - bytes.length, 0),
      ...bytes.reversed,
    ]);
  }
}

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  final int iterations;
  final int saltLength;
  final int keyLength;

  const PasswordHasher({
    this.iterations = 100000,
    this.saltLength = 16,
    this.keyLength = 32,
  });

  /// The resulting hash string is ready to be stored in the `password_hash` or `pin_hash` column.
  String hash(String plainPassword) {
    if (plainPassword.isEmpty) {
      throw ArgumentError('Password cannot be empty.');
    }

    final salt = _generateSalt(saltLength);
    final derivedKey = _pbkdf2(
      password: utf8.encode(plainPassword),
      salt: salt,
      iterations: iterations,
      keyLength: keyLength,
    );

    final saltB64 = base64Encode(salt);
    final hashB64 = base64Encode(derivedKey);

    return '\$pbkdf2-sha256\$i=$iterations\$$saltB64\$$hashB64';
  }

  /// Verifies that the plain password matches the hash from the database (constant-time).
  bool verify(String plainPassword, String encodedHash) {
    final parts = encodedHash.split('\$');
    // Format: ['', 'pbkdf2-sha256', 'i=100000', '<salt>', '<hash>']
    if (parts.length != 5 || parts[1] != 'pbkdf2-sha256') {
      return false;
    }

    final iterPart = parts[2];
    if (!iterPart.startsWith('i=')) return false;

    final parsedIterations = int.tryParse(iterPart.substring(2));
    if (parsedIterations == null || parsedIterations <= 0) return false;

    try {
      final salt = base64Decode(parts[3]);
      final expectedHash = base64Decode(parts[4]);

      final actualHash = _pbkdf2(
        password: utf8.encode(plainPassword),
        salt: salt,
        iterations: parsedIterations,
        keyLength: expectedHash.length,
      );

      return _constantTimeEquals(actualHash, expectedHash);
    } catch (_) {
      return false;
    }
  }

  Uint8List _generateSalt(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  Uint8List _pbkdf2({
    required List<int> password,
    required List<int> salt,
    required int iterations,
    required int keyLength,
  }) {
    const hashLen = 32; // SHA-256 output size in bytes
    final blockCount = (keyLength / hashLen).ceil();
    final hmac = Hmac(sha256, password);
    final result = BytesBuilder(copy: false);

    for (var blockIndex = 1; blockIndex <= blockCount; blockIndex++) {
      final blockBytes = Uint8List(4)
        ..buffer.asByteData().setUint32(0, blockIndex, Endian.big);

      var u = hmac.convert([...salt, ...blockBytes]).bytes;
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }
      result.add(t);
    }

    return Uint8List.sublistView(result.toBytes(), 0, keyLength);
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

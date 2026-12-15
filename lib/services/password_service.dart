import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordService {
  static const String algorithmName = 'pbkdf2_sha256';
  static const int iterations = 600000;
  static const int saltLength = 16;
  static const int hashLength = 32;

  // Générateur aléatoire cryptographiquement sécurisé
  static final Random _random = Random.secure();

  // Générer un sel aléatoire
  static List<int> _generateSalt() {
    return List<int>.generate(saltLength, (_) => _random.nextInt(256));
  }

  // Dériver une empreinte à partir du mot de passe
  static Future<List<int>> _deriveHash(String password, List<int> salt) async {
    final algorithm = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: hashLength * 8,
    );

    final secretKey = await algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    return secretKey.extractBytes();
  }

  // Sécuriser un mot de passe avant son stockage
  static Future<String> hashPassword(String password) async {
    if (password.isEmpty) {
      throw ArgumentError('Le mot de passe ne peut pas être vide.');
    }

    final salt = _generateSalt();

    final hash = await _deriveHash(password, salt);

    return [
      algorithmName,
      iterations.toString(),
      base64Encode(salt),
      base64Encode(hash),
    ].join(r'$');
  }

  // Vérifier un mot de passe lors de la connexion
  static Future<bool> verifyPassword(String password, String storedHash) async {
    if (password.isEmpty) {
      return false;
    }

    try {
      final parts = storedHash.split(r'$');

      if (parts.length != 4) {
        return false;
      }

      if (parts[0] != algorithmName) {
        return false;
      }

      if (int.tryParse(parts[1]) != iterations) {
        return false;
      }

      final salt = base64Decode(parts[2]);
      final originalHash = base64Decode(parts[3]);

      if (salt.length != saltLength || originalHash.length != hashLength) {
        return false;
      }

      final computedHash = await _deriveHash(password, salt);

      return _constantTimeEquals(originalHash, computedHash);
    } on FormatException {
      return false;
    }
  }

  // Comparaison sans arrêt anticipé
  static bool _constantTimeEquals(List<int> first, List<int> second) {
    if (first.length != second.length) {
      return false;
    }

    int difference = 0;

    for (int i = 0; i < first.length; i++) {
      difference |= first[i] ^ second[i];
    }

    return difference == 0;
  }
}

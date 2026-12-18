import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CryptoService {
  CryptoService._(this._preferences);

  static const _keyPreference = 'crypto_aes_key';
  static final Uint8List _associatedData = Uint8List.fromList(
    'wisata_candi'.codeUnits,
  );
  static final Logger _logger = Logger();

  final SharedPreferences _preferences;

  static Future<CryptoService> create() async {
    final preferences = await SharedPreferences.getInstance();
    return CryptoService._(preferences);
  }

  Future<String> encryptText(String plainText) async {
    try {
      final key = await _getOrCreateKey();
      final iv = encrypt.IV.fromSecureRandom(12);
      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.gcm),
      );
      final encrypted = encrypter.encrypt(
        plainText,
        iv: iv,
        associatedData: _associatedData,
      );
      _logger.d('Teks berhasil dienkripsi.');
      return '${iv.base64}:${encrypted.base64}';
    } catch (error) {
      _logger.e('Gagal mengenkripsi teks.', error: error);
      rethrow;
    }
  }

  Future<String?> decryptText(String? payload) async {
    if (payload == null || !payload.contains(':')) {
      return null;
    }

    try {
      final keyString = _preferences.getString(_keyPreference);
      if (keyString == null) {
        return null;
      }

      final parts = payload.split(':');
      if (parts.length != 2) {
        return null;
      }

      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(parts.first);
      final encrypter = encrypt.Encrypter(
        encrypt.AES(key, mode: encrypt.AESMode.gcm),
      );
      final decrypted = encrypter.decrypt64(
        parts.last,
        iv: iv,
        associatedData: _associatedData,
      );
      _logger.d('Teks berhasil didekripsi.');
      return decrypted;
    } catch (error) {
      _logger.e('Gagal mendekripsi teks.', error: error);
      return null;
    }
  }

  Future<encrypt.Key> _getOrCreateKey() async {
    final savedKey = _preferences.getString(_keyPreference);
    if (savedKey != null) {
      return encrypt.Key.fromBase64(savedKey);
    }

    final key = encrypt.Key.fromSecureRandom(32);
    final saved = await _preferences.setString(_keyPreference, key.base64);
    if (!saved) {
      throw Exception('Kunci AES gagal disimpan.');
    }
    _logger.d('Kunci AES baru dibuat dan disimpan secara lokal.');
    return key;
  }
}

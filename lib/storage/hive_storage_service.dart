import 'dart:convert';
import 'dart:math';

import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hive_boxes.dart';

class HiveStorageService {
  static const _encryptionKeyPref = 'hive_encryption_key';

  Future<List<int>> _loadOrCreateKey() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_encryptionKeyPref);
    if (existing != null) return base64Decode(existing);
    final random = Random.secure();
    final key = List<int>.generate(32, (_) => random.nextInt(256));
    await prefs.setString(_encryptionKeyPref, base64Encode(key));
    return key;
  }

  Future<void> init() async {
    final key = await _loadOrCreateKey();
    final cipher = HiveAesCipher(key);
    for (final box in [...HiveBoxes.allHistory, HiveBoxes.settings]) {
      if (!Hive.isBoxOpen(box)) {
        await Hive.openBox<dynamic>(box, encryptionCipher: cipher);
      }
    }
  }

  Future<void> saveHistory(String box, Map<String, dynamic> payload) async {
    await Hive.box<dynamic>(box).add(payload);
  }
}

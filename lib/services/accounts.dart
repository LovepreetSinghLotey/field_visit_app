import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'visit_service.dart';

class Accounts extends ChangeNotifier {
  Accounts(this.open, {this.storage = const FlutterSecureStorage()});
  final VisitService Function(String) open;
  final FlutterSecureStorage storage;
  static const key = 'fieldlog.profiles.v1';
  static const sessionKey = 'fieldlog.session.v1';
  Map<String, dynamic> _profiles = {};
  String? active;
  VisitService? visits;
  String get name => _profiles[active]['name'];
  ThemeMode mode = ThemeMode.system;
  bool get isNew => _profiles.isEmpty;
  Future<void> load() async {
    final data = await storage.read(key: key);
    if (data != null) {
      final json = jsonDecode(data);
      _profiles = json['profiles'];
      mode = ThemeMode.values.byName(json['theme']);
      final email = await storage.read(key: sessionKey);
      if (email != null && _profiles.containsKey(email)) {
        visits = open(_profiles[email]['db']);
        active = email;
      }
    }
  }

  Future<void> _persist(Map<String, dynamic> profiles, ThemeMode theme) =>
      storage.write(
        key: key,
        value: jsonEncode({'profiles': profiles, 'theme': theme.name}),
      );
  Future<void> appearance(ThemeMode next) async {
    await _persist(_profiles, next);
    mode = next;
    notifyListeners();
  }

  String _digest(String salt, String pin) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();
  Future<String?> authenticate(
    String user,
    String pin, {
    String? displayName,
  }) async {
    final email = user.trim().toLowerCase();
    final records = Map<String, dynamic>.of(_profiles);
    final creating = displayName != null;
    if (creating && records.containsKey(email)) {
      return 'This email already has a profile.';
    }
    if (!creating && !records.containsKey(email)) {
      return 'No profile found on this phone.';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) return 'Enter a six-digit PIN.';
    if (creating) {
      final salt = const Uuid().v4();
      records[email] = {
        'name': displayName.trim(),
        'db': records.isEmpty ? 'default' : const Uuid().v4(),
        'salt': salt,
        'hash': _digest(salt, pin),
      };
    }
    final record = Map<String, dynamic>.from(records[email]);
    records[email] = record;
    final now = DateTime.now().millisecondsSinceEpoch;
    if ((record['until'] ?? 0) > now) {
      return 'Too many attempts. Try again in a minute.';
    }
    final valid = _digest(record['salt'], pin) == record['hash'];
    final attempts = valid ? 0 : (record['attempts'] ?? 0) + 1;
    record['attempts'] = attempts % 5;
    record['until'] = attempts >= 5 ? now + 60000 : 0;
    await _persist(records, mode);
    _profiles = records;
    if (!valid) return 'Incorrect PIN.';
    final service = open(record['db']);
    await storage.write(key: sessionKey, value: email);
    visits = service;
    active = email;
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    await storage.delete(key: sessionKey);
    active = null;
    visits = null;
    notifyListeners();
  }
}

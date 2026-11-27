import "dart:async";
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firebase Authentication through the public Identity Toolkit REST API.
/// The web API key is a public identifier (not a secret); access is governed
/// by Firebase Auth rules. Only email, password and tokens are used. No
/// learning data is sent to Firebase.
class AuthService extends ChangeNotifier {
  static const apiKey = 'AIzaSyBDDbC82i8Tp5ufG3mf-hvVCeSuNx36ZV4';
  static const _base = 'https://identitytoolkit.googleapis.com/v1/accounts:';

  String? email, idToken, refreshToken;
  bool emailVerified = false;

  bool get signedIn => idToken != null;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    email = p.getString('auth_email');
    idToken = p.getString('auth_id');
    refreshToken = p.getString('auth_refresh');
    emailVerified = p.getBool('auth_ver') ?? false;
  }

  Future<void> _store() async {
    final p = await SharedPreferences.getInstance();
    if (idToken == null) {
      for (final k in ['auth_email', 'auth_id', 'auth_refresh', 'auth_ver']) {
        await p.remove(k);
      }
    } else {
      await p.setString('auth_email', email ?? '');
      await p.setString('auth_id', idToken!);
      await p.setString('auth_refresh', refreshToken ?? '');
      await p.setBool('auth_ver', emailVerified);
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> _post(String method, Map<String, dynamic> body) async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final req = await c.postUrl(Uri.parse('$_base$method?key=$apiKey'));
      req.headers.contentType = ContentType.json;
      req.add(utf8.encode(jsonEncode(body)));
      final res = await req.close().timeout(const Duration(seconds: 20));
      final text = await res.transform(utf8.decoder).join();
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (res.statusCode >= 400) {
        throw AuthException(friendly((j['error']?['message'] ?? 'UNKNOWN').toString()));
      }
      return j;
    } on SocketException {
      throw AuthException('offline');
    } on TimeoutException {
      throw AuthException('offline');
    } on HandshakeException {
      throw AuthException('offline');
    } finally {
      c.close();
    }
  }

  /// Maps Firebase error codes to stable keys the UI translates.
  static String friendly(String code) {
    final c = code.split(' ').first;
    switch (c) {
      case 'EMAIL_EXISTS':
        return 'exists';
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'INVALID_PASSWORD':
      case 'EMAIL_NOT_FOUND':
        return 'invalid';
      case 'WEAK_PASSWORD':
        return 'weak';
      case 'INVALID_EMAIL':
        return 'bademail';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'toomany';
      case 'USER_DISABLED':
        return 'disabled';
      default:
        return 'unknown';
    }
  }

  Future<void> _apply(Map<String, dynamic> j) async {
    idToken = j['idToken'];
    refreshToken = j['refreshToken'];
    email = j['email'] ?? email;
    await _store();
  }

  Future<void> signUp(String em, String pw) async {
    final j = await _post('signUp', {'email': em, 'password': pw, 'returnSecureToken': true});
    emailVerified = false;
    await _apply(j);
    try {
      await sendVerification();
    } catch (_) {}
  }

  Future<void> signIn(String em, String pw) async {
    final j = await _post('signInWithPassword', {'email': em, 'password': pw, 'returnSecureToken': true});
    await _apply(j);
    await refreshVerified();
  }

  Future<void> sendVerification() async {
    if (idToken == null) return;
    await _post('sendOobCode', {'requestType': 'VERIFY_EMAIL', 'idToken': idToken});
  }

  Future<void> sendReset(String em) async {
    await _post('sendOobCode', {'requestType': 'PASSWORD_RESET', 'email': em});
  }

  Future<void> refreshVerified() async {
    if (idToken == null) return;
    final j = await _post('lookup', {'idToken': idToken});
    final users = j['users'] as List?;
    emailVerified = users != null && users.isNotEmpty && users.first['emailVerified'] == true;
    await _store();
  }

  Future<void> signOut() async {
    email = idToken = refreshToken = null;
    emailVerified = false;
    await _store();
  }
}

class AuthException implements Exception {
  final String code;
  AuthException(this.code);
  @override
  String toString() => code;
}

import 'package:shared_preferences/shared_preferences.dart';
import 'password_hasher.dart';

/// حساب محلي بسيط يعمل دون إنترنت. لا يرسل أي بيانات إلى خادم خارجي.
class LocalAuthService {
  static const _userNameKey = 'local_auth_user_name';
  static const _emailKey = 'local_auth_email';
  static const _passwordKey = 'local_auth_password';
  static const _modeKey = 'local_auth_mode';

  Future<bool> get isSignedIn async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_modeKey) != null;
  }

  Future<String?> get displayName async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  Future<void> register({required String name, required String email, required String password}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name.trim());
    await prefs.setString(_emailKey, email.trim().toLowerCase());
    await prefs.setString(_passwordKey, PasswordHasher.hash(password));
    await prefs.setString(_modeKey, 'local');
  }

  Future<bool> login({required String email, required String password}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);
    if (savedEmail != email.trim().toLowerCase() || savedPassword == null) return false;
    if (PasswordHasher.isModern(savedPassword)) {
      if (!PasswordHasher.verify(password, savedPassword)) return false;
    } else {
      // حساب قديم بكلمة مرور نصية: نتحقق ثم نرحّل إلى التجزئة
      if (savedPassword != password) return false;
      await prefs.setString(_passwordKey, PasswordHasher.hash(password));
    }
    await prefs.setString(_modeKey, 'local');
    return true;
  }

  Future<void> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, 'ضيف');
    await prefs.setString(_modeKey, 'guest');
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_modeKey);
  }
}

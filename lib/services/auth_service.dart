import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';

class AuthService {
  static const String _keyEmail = 'email';
  static const String _keyPassword = 'password';
  static const String _keyRemember = 'remember';
  static const String _keyIsLoggedIn = 'isLoggedIn';

  // Login
  Future<bool> login(String email, String password, bool remember) async {
    final user = await DatabaseHelper.instance.login(email, password);
    
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      
      if (remember) {
        await prefs.setString(_keyEmail, email);
        await prefs.setString(_keyPassword, password);
        await prefs.setBool(_keyRemember, true);
      } else {
        await prefs.remove(_keyEmail);
        await prefs.remove(_keyPassword);
        await prefs.setBool(_keyRemember, false);
      }
      
      return true;
    }
    
    return false;
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  // Verificar si está logueado
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  // Obtener credenciales guardadas
  Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_keyRemember) ?? false;
    
    if (remember) {
      return {
        'email': prefs.getString(_keyEmail),
        'password': prefs.getString(_keyPassword),
      };
    }
    
    return {'email': null, 'password': null};
  }

  // Verificar si debe recordar credenciales
  Future<bool> shouldRemember() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRemember) ?? false;
  }
}
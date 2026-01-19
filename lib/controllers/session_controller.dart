import 'package:flutter/material.dart';

enum UserRole { user, admin }

class SessionController extends ChangeNotifier {
  String? _email;
  UserRole? _role;

  String? get email => _email;
  UserRole? get role => _role;
  bool get isLoggedIn => _email != null && _role != null;

  bool login(String email, String password) {
    final e = email.trim().toLowerCase();
    final p = password;

    // demo credential
    if (p != "123456") return false;

    if (e == "user@hr.com") {
      _email = e;
      _role = UserRole.user;
      notifyListeners();
      return true;
    }
    if (e == "admin@hr.com") {
      _email = e;
      _role = UserRole.admin;
      notifyListeners();
      return true;
    }

    return false;
  }

  void logout() {
    _email = null;
    _role = null;
    notifyListeners();
  }
}

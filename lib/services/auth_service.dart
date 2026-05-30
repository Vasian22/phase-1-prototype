import 'package:flutter/material.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _currentUserEmail;
  String? _currentUserRole; // 'patient' or 'doctor'
  String? _currentUserName;
  String? _currentUserId;

  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserRole => _currentUserRole;
  String? get currentUserName => _currentUserName;
  String? get currentUserId => _currentUserId;

  bool get isAuthenticated => _currentUserEmail != null;

  Future<bool> login(String email, String password) async {
    // Simulate API network delay
    await Future.delayed(const Duration(milliseconds: 800));

    _currentUserEmail = email.trim().toLowerCase();
    
    // Role selection is NOT shown during login. Role is determined by email.
    if (_currentUserEmail == 'doctor@patientcare.com' || _currentUserEmail!.endsWith('@doctor.com')) {
      _currentUserRole = 'doctor';
      _currentUserName = 'Dr. Sarah Connor';
      _currentUserId = 'doc_1';
    } else {
      _currentUserRole = 'patient';
      // If it's a specific mock patient email, set specific ID/Name
      if (_currentUserEmail == 'alex@patientcare.com') {
        _currentUserName = 'Alex Rivera';
        _currentUserId = 'pat_1';
      } else {
        _currentUserName = 'John Doe';
        _currentUserId = 'pat_temp';
      }
    }

    notifyListeners();
    return true;
  }

  void logout() {
    _currentUserEmail = null;
    _currentUserRole = null;
    _currentUserName = null;
    _currentUserId = null;
    notifyListeners();
  }
}

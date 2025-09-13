import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  AppUser? _currentUser;
  bool _isSignedIn = false;

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _isSignedIn;

  Future<void> initialize() async {
    await _loadUserFromLocal();
  }

  Future<AppUser?> signInWithDemo() async {
    try {
      final demoUser = AppUser(
        id: 'demo_user_123',
        email: 'demo@moneytracker.com',
        name: 'Demo User',
        photoUrl: null,
      );
      
      _currentUser = demoUser;
      _isSignedIn = true;
      await _saveUserToLocal(demoUser);
      notifyListeners();
      return demoUser;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      _currentUser = null;
      _isSignedIn = false;
      await _clearUserFromLocal();
      notifyListeners();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  Future<AppUser?> getCurrentUser() async {
    return _currentUser;
  }

  Future<void> _saveUserToLocal(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user.toJson()));
  }

  Future<void> _loadUserFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');
    if (userJson != null) {
      _currentUser = AppUser.fromJson(jsonDecode(userJson));
      _isSignedIn = true;
    }
  }

  Future<void> _clearUserFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
  }
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';
import 'transaction_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  late Box<AppUser> _userBox;
  late Box<String> _userIndexBox; // For email to user ID mapping
  AppUser? _currentUser;
  bool _isSignedIn = false;
  
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: "1054975061782-2oe4hcblt2g8dpbcq6egse7opnkru7nf.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _isSignedIn;

  Future<void> initialize() async {
    _userBox = await Hive.openBox<AppUser>('users');
    _userIndexBox = await Hive.openBox<String>('user_index');
    await _loadUserFromLocal();
  }

  Future<AppUser?> signInWithGoogle() async {
    try {
      print('Starting Google Sign-In...');
      
      // Trigger the authentication flow
      // Try silent sign-in first
      GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();
      
      // If silent sign-in fails, use the regular sign-in
      if (googleUser == null) {
        googleUser = await _googleSignIn.signIn();
      }
      
      print('Google user: $googleUser');
      
      if (googleUser == null) {
        print('User cancelled Google Sign-In');
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      print('Google auth: ${googleAuth.accessToken != null ? 'Access token received' : 'No access token'}');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? firebaseUser = userCredential.user;
      print('Firebase user: $firebaseUser');

      if (firebaseUser != null) {
        final appUser = AppUser(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? 'Google User',
          photoUrl: firebaseUser.photoURL,
          balance: 0.0,
          createdAt: DateTime.now(),
        );
        
        // Save user to Hive and user index
        await _userBox.put(appUser.id, appUser);
        await _userIndexBox.put(appUser.email.toLowerCase(), appUser.id);
        
        _currentUser = appUser;
        _isSignedIn = true;
        await _saveUserToLocal(appUser);
        
        // Set current user in transaction service
        TransactionService().setCurrentUser(appUser.id);
        
        notifyListeners();
        print('Successfully signed in with Google: ${appUser.name}');
        return appUser;
      }
      
      print('Firebase user is null');
      return null;
    } catch (e) {
      print('Error signing in with Google: $e');
      return null;
    }
  }

  Future<AppUser?> signUpWithEmail(String name, String email, String password) async {
    try {
      print('=== SIGN UP PROCESS START ===');
      print('Attempting to sign up user: $email');
      print('User name: $name');
      
      // Check if user already exists
      if (_userIndexBox.containsKey(email.toLowerCase())) {
        print('User already exists in index: $email');
        throw Exception('User with this email already exists');
      }

      // Generate unique user ID
      final userId = _generateUserId();
      print('Generated user ID: $userId');
      
      // Hash password
      final hashedPassword = _hashPassword(password);
      print('Password hashed successfully');
      
      // Create new user
      final newUser = AppUser(
        id: userId,
        email: email.toLowerCase(),
        name: name,
        password: hashedPassword,
        createdAt: DateTime.now(),
        balance: 0.0,
      );
      print('Created user object: ${newUser.name} (${newUser.email})');

      // Save user to Hive
      await _userBox.put(userId, newUser);
      print('User saved to Hive box');
      
      await _userIndexBox.put(email.toLowerCase(), userId);
      print('User email added to index');

      // Sign in the new user
      _currentUser = newUser;
      _isSignedIn = true;
      await _saveUserToLocal(newUser);
      print('User signed in locally');
      
      // Set current user in transaction service
      TransactionService().setCurrentUser(newUser.id);
      print('User set in transaction service');
      
      notifyListeners();
      print('Listeners notified');

      print('Successfully created user: ${newUser.name}');
      print('=== SIGN UP PROCESS COMPLETE ===');
      return newUser;
    } catch (e) {
      print('Error signing up: $e');
      print('=== SIGN UP PROCESS FAILED ===');
      rethrow;
    }
  }

  Future<AppUser?> signInWithEmail(String email, String password) async {
    try {
      print('=== SIGN IN PROCESS START ===');
      print('Attempting to sign in user: $email');
      
      // Check if user exists
      final userId = _userIndexBox.get(email.toLowerCase());
      print('User ID from index: $userId');
      if (userId == null) {
        print('User not found in index for email: $email');
        print('Available users in index: ${_userIndexBox.keys.toList()}');
        throw Exception('User not found');
      }

      // Get user from Hive
      final user = _userBox.get(userId);
      if (user == null) {
        print('User data not found in Hive for ID: $userId');
        throw Exception('User data not found');
      }
      print('Found user: ${user.name} (${user.email})');

      // Verify password
      final hashedPassword = _hashPassword(password);
      if (user.password != hashedPassword) {
        print('Password verification failed');
        throw Exception('Invalid password');
      }
      print('Password verified successfully');

      // Update last login
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await _userBox.put(userId, updatedUser);
      print('Last login updated');

      // Sign in the user
      _currentUser = updatedUser;
      _isSignedIn = true;
      await _saveUserToLocal(updatedUser);
      print('User signed in locally');
      
      // Set current user in transaction service
      TransactionService().setCurrentUser(updatedUser.id);
      print('User set in transaction service');
      
      notifyListeners();
      print('Listeners notified');

      print('Successfully signed in: ${updatedUser.name}');
      print('=== SIGN IN PROCESS COMPLETE ===');
      return updatedUser;
    } catch (e) {
      print('Error signing in: $e');
      print('=== SIGN IN PROCESS FAILED ===');
      rethrow;
    }
  }

  Future<AppUser?> signInWithDemo() async {
    try {
      final demoUser = AppUser(
        id: 'demo_user_123',
        email: 'demo@moneytracker.com',
        name: 'Demo User',
        photoUrl: null,
        balance: 0.0,
        createdAt: DateTime.now(),
      );
      
      _currentUser = demoUser;
      _isSignedIn = true;
      await _saveUserToLocal(demoUser);
      
      // Set current user in transaction service
      TransactionService().setCurrentUser(demoUser.id);
      
      notifyListeners();
      return demoUser;
    } catch (e) {
      print('Error signing in: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      print('=== SIGNING OUT USER ===');
      print('Current user: ${_currentUser?.name}');
      
      // Sign out from Firebase
      await _auth.signOut();
      print('Signed out from Firebase');
      
      // Sign out from Google
      await _googleSignIn.signOut();
      print('Signed out from Google');
      
      _currentUser = null;
      _isSignedIn = false;
      await _clearUserFromLocal();
      print('Cleared user from local storage');
      
      // Clear current user from transaction service
      TransactionService().setCurrentUser(null);
      print('Cleared user from transaction service');
      
      notifyListeners();
      print('=== SIGN OUT COMPLETE ===');
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  Future<AppUser?> getCurrentUser() async {
    return _currentUser;
  }

  Future<void> _saveUserToLocal(AppUser user) async {
    print('Saving user to local storage: ${user.name}');
    await _userBox.put('current_user', user);
    await _userBox.flush(); // Force write to disk
    print('User saved successfully');
  }

  Future<void> _loadUserFromLocal() async {
    print('=== LOADING USER FROM LOCAL STORAGE ===');
    final user = _userBox.get('current_user');
    print('User from local storage: $user');
    print('User box keys: ${_userBox.keys.toList()}');
    print('User index box keys: ${_userIndexBox.keys.toList()}');
    
    if (user != null) {
      _currentUser = user;
      _isSignedIn = true;
      
      // Set current user in transaction service
      TransactionService().setCurrentUser(user.id);
      print('User session restored: ${user.name} (${user.email})');
      print('Current user ID set: ${user.id}');
      print('=== USER SESSION RESTORED ===');
    } else {
      print('No user found in local storage');
      print('=== NO USER SESSION ===');
    }
  }

  Future<void> _clearUserFromLocal() async {
    await _userBox.delete('current_user');
  }

  String _generateUserId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = (timestamp % 10000).toString().padLeft(4, '0');
    return 'user_${timestamp}_$random';
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Get user-specific data box name
  String _getUserDataBoxName(String userId) {
    return 'user_data_$userId';
  }

  // Get all users (for admin purposes)
  List<AppUser> getAllUsers() {
    return _userBox.values.toList();
  }

  // Delete user account
  Future<bool> deleteUser(String userId) async {
    try {
      final user = _userBox.get(userId);
      if (user != null) {
        // Remove from user index
        await _userIndexBox.delete(user.email);
        
        // Remove user data
        await _userBox.delete(userId);
        
        // If this is the current user, sign them out
        if (_currentUser?.id == userId) {
          await signOut();
        }
        
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  // Clear all user data (for testing)
  Future<void> clearAllUserData() async {
    try {
      await _userBox.clear();
      await _userIndexBox.clear();
      _currentUser = null;
      _isSignedIn = false;
      TransactionService().setCurrentUser(null);
      notifyListeners();
      print('All user data cleared');
    } catch (e) {
      print('Error clearing user data: $e');
    }
  }

  // Ensure all data is saved to disk
  Future<void> saveAllData() async {
    try {
      await _userBox.flush();
      await _userIndexBox.flush();
      await TransactionService().saveAllData();
      print('All data saved to disk');
    } catch (e) {
      print('Error saving data: $e');
    }
  }

  // Modern Google Sign-In with button (for web)
  Future<AppUser?> signInWithGoogleButton() async {
    try {
      print('Starting Google Sign-In with button...');
      
      // For web, we'll use the regular signIn method but with better error handling
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      print('Google user: $googleUser');
      
      if (googleUser == null) {
        print('User cancelled Google Sign-In');
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      print('Google auth: ${googleAuth.accessToken != null ? 'Access token received' : 'No access token'}');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? firebaseUser = userCredential.user;
      print('Firebase user: $firebaseUser');

      if (firebaseUser != null) {
        final appUser = AppUser(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          name: firebaseUser.displayName ?? 'Google User',
          photoUrl: firebaseUser.photoURL,
          balance: 0.0,
          createdAt: DateTime.now(),
        );
        
        // Save user to Hive and user index
        await _userBox.put(appUser.id, appUser);
        await _userIndexBox.put(appUser.email.toLowerCase(), appUser.id);
        
        _currentUser = appUser;
        _isSignedIn = true;
        await _saveUserToLocal(appUser);
        
        // Set current user in transaction service
        TransactionService().setCurrentUser(appUser.id);
        
        notifyListeners();
        print('Successfully signed in with Google: ${appUser.name}');
        return appUser;
      }
      
      print('Firebase user is null');
      return null;
    } catch (e) {
      print('Error signing in with Google: $e');
      return null;
    }
  }
}

import 'dart:io';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/data/local_service/local_storage.dart';
import 'package:flutter_application_1/util/exeption.dart';
import 'package:uuid/uuid.dart';

class LocalAuthentication {
  static const String _currentUserKey = 'current_user_id';
  static const String _usersKey = 'users_data';

  // Get current user ID
  Future<String?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  // Set current user ID
  Future<void> setCurrentUserId(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, uid);
  }

  // Hash password
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Login
  Future<void> Login({required String email, required String password}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = Map<String, dynamic>.from(json.decode(usersJson));

      // Find user by email
      String? userId;
      Map<String, dynamic>? userData;
      
      for (var entry in users.entries) {
        final user = entry.value as Map<String, dynamic>;
        if (user['email'] == email.trim()) {
          userId = entry.key;
          userData = user;
          break;
        }
      }

      if (userId == null || userData == null) {
        throw exceptions('User not found');
      }

      // Verify password
      final hashedPassword = _hashPassword(password.trim());
      if (userData['password'] != hashedPassword) {
        throw exceptions('Incorrect password');
      }

      // Set current user
      await setCurrentUserId(userId);
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  // Signup
  Future<void> Signup({
    required String email,
    required String password,
    required String passwordConfirme,
    required String username,
    required String bio,
    required File profile,
  }) async {
    String profilePath = '';
    
    try {
      if (email.isEmpty || password.isEmpty || username.isEmpty || bio.isEmpty) {
        throw exceptions('enter all the fields');
      }

      if (password != passwordConfirme) {
        throw exceptions('password and confirm password should be same');
      }

      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey) ?? '{}';
      final users = Map<String, dynamic>.from(json.decode(usersJson));

      // Check if email already exists
      for (var user in users.values) {
        final userData = user as Map<String, dynamic>;
        if (userData['email'] == email.trim()) {
          throw exceptions('Email already in use');
        }
      }

      // Generate user ID
      final userId = Uuid().v4();

      // Save profile image locally
      if (profile.path.isNotEmpty && profile.existsSync()) {
        profilePath = await LocalStorage().saveFile(
          'Profile',
          userId,
          profile,
        );
      }

      // Create user data
      users[userId] = {
        'email': email.trim(),
        'username': username,
        'bio': bio,
        'profile': profilePath,
        'password': _hashPassword(password.trim()),
      };

      // Save users data
      await prefs.setString(_usersKey, json.encode(users));

      // Set current user
      await setCurrentUserId(userId);

      // Create user in local database
      await LocalDatabase().createUser(
        uid: userId,
        email: email.trim(),
        username: username,
        bio: bio,
        profile: profilePath,
      );
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final userId = await getCurrentUserId();
    return userId != null;
  }
}

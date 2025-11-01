import 'dart:io';
import 'package:flutter_application_1/data/local_service/local_auth.dart';
import 'package:flutter_application_1/util/exeption.dart';

class Authentication {
  final LocalAuthentication _auth = LocalAuthentication();
  
  Future<void> Login({required String email, required String password}) async {
    try {
      await _auth.Login(email: email, password: password);
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<void> Signup({
    required String email,
    required String password,
    required String passwordConfirme,
    required String username,
    required String bio,
    required File profile,
  }) async {
    try {
      await _auth.Signup(
        email: email,
        password: password,
        passwordConfirme: passwordConfirme,
        username: username,
        bio: bio,
        profile: profile,
      );
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<void> logout() async {
    await _auth.logout();
  }

  Future<bool> isLoggedIn() async {
    return await _auth.isLoggedIn();
  }

  Future<String?> getCurrentUserId() async {
    return await _auth.getCurrentUserId();
  }
}

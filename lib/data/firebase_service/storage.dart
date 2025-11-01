import 'dart:io';
import 'package:flutter_application_1/data/local_service/local_storage.dart';
import 'package:flutter_application_1/data/local_service/local_auth.dart';

class StorageMethod {
  final LocalStorage _storage = LocalStorage();
  final LocalAuthentication _auth = LocalAuthentication();

  Future<String> uploadImageToStorage(String name, File file) async {
    // Get current user ID
    final userId = await _auth.getCurrentUserId();
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    // Save file locally and return the path
    final filePath = await _storage.saveFile(name, userId, file);
    return filePath;
  }
}

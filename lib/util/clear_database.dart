import 'package:hive_flutter/hive_flutter.dart';

class DatabaseCleaner {
  static Future<void> clearAllData() async {
    try {
      // Clear all boxes
      final boxes = ['users', 'posts', 'reels', 'comments'];
      
      for (String boxName in boxes) {
        try {
          final box = Hive.box(boxName);
          await box.clear();
          print('Cleared $boxName box');
        } catch (e) {
          print('Error clearing $boxName: $e');
        }
      }
      
      print('All database boxes cleared successfully');
    } catch (e) {
      print('Error clearing database: $e');
    }
  }
  
  static Future<void> clearPostsOnly() async {
    try {
      final box = Hive.box('posts');
      await box.clear();
      print('Posts cleared successfully');
    } catch (e) {
      print('Error clearing posts: $e');
    }
  }
}

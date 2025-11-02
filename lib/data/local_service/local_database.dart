import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_application_1/data/model/usermodel.dart';
import 'package:flutter_application_1/util/exeption.dart';
import 'package:uuid/uuid.dart';

class LocalDatabase {
  static const String _usersBox = 'users';
  static const String _postsBox = 'posts';
  static const String _reelsBox = 'reels';
  static const String _commentsBox = 'comments';

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_usersBox);
    await Hive.openBox(_postsBox);
    await Hive.openBox(_reelsBox);
    await Hive.openBox(_commentsBox);
  }

  // Get box
  Box _getBox(String boxName) {
    return Hive.box(boxName);
  }

  // Create User
  Future<bool> createUser({
    required String uid,
    required String email,
    required String username,
    required String bio,
    required String profile,
  }) async {
    try {
      final box = _getBox(_usersBox);
      await box.put(uid, {
        'email': email,
        'username': username,
        'bio': bio,
        'profile': profile,
        'followers': [],
        'following': [],
      });
      return true;
    } catch (e) {
      throw exceptions('Failed to create user: $e');
    }
  }

  // Get User
  Future<Usermodel> getUser({String? UID, required String currentUserId}) async {
    try {
      final box = _getBox(_usersBox);
      final userId = UID ?? currentUserId;
      final userData = box.get(userId);
      
      if (userData == null) {
        throw exceptions('User not found');
      }

      return Usermodel(
        userData['bio'] ?? '',
        userData['email'] ?? '',
        List.from(userData['followers'] ?? []),
        List.from(userData['following'] ?? []),
        userData['profile'] ?? '',
        userData['username'] ?? '',
      );
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  // Create Post
  Future<bool> createPost({
    required String postImage,
    required String caption,
    required String location,
    required String currentUserId,
  }) async {
    try {
      final uid = Uuid().v4();
      final data = DateTime.now();
      final user = await getUser(currentUserId: currentUserId);
      
      final box = _getBox(_postsBox);
      await box.put(uid, {
        'postImage': postImage,
        'username': user.username,
        'profileImage': user.profile,
        'caption': caption,
        'location': location,
        'uid': currentUserId,
        'postId': uid,
        'like': [],
        'time': data.toIso8601String(),
      });
      return true;
    } catch (e) {
      throw exceptions('Failed to create post: $e');
    }
  }

  // Create Reels
  Future<bool> createReels({
    required String video,
    required String caption,
    required String currentUserId,
  }) async {
    try {
      final uid = Uuid().v4();
      final data = DateTime.now();
      final user = await getUser(currentUserId: currentUserId);
      
      final box = _getBox(_reelsBox);
      await box.put(uid, {
        'reelsvideo': video,
        'username': user.username,
        'profileImage': user.profile,
        'caption': caption,
        'uid': currentUserId,
        'postId': uid,
        'like': [],
        'time': data.toIso8601String(),
      });
      return true;
    } catch (e) {
      throw exceptions('Failed to create reels: $e');
    }
  }

  // Add Comment
  Future<bool> addComment({
    required String comment,
    required String type,
    required String itemId,
    required String currentUserId,
  }) async {
    try {
      final uid = Uuid().v4();
      final user = await getUser(currentUserId: currentUserId);
      
      final box = _getBox(_commentsBox);
      final commentKey = '${type}_${itemId}_$uid';
      
      await box.put(commentKey, {
        'comment': comment,
        'username': user.username,
        'profileImage': user.profile,
        'CommentUid': uid,
        'itemId': itemId,
        'type': type,
      });
      return true;
    } catch (e) {
      throw exceptions('Failed to add comment: $e');
    }
  }

  // Get Comments for a post/reel
  Future<List<Map<String, dynamic>>> getComments({
    required String type,
    required String itemId,
  }) async {
    try {
      final box = _getBox(_commentsBox);
      final allComments = box.toMap();
      
      final comments = <Map<String, dynamic>>[];
      allComments.forEach((key, value) {
        if (key.toString().startsWith('${type}_$itemId')) {
          comments.add(Map<String, dynamic>.from(value));
        }
      });
      
      return comments;
    } catch (e) {
      return [];
    }
  }

  // Toggle Like
  Future<String> toggleLike({
    required List like,
    required String type,
    required String uid,
    required String postId,
  }) async {
    try {
      final box = _getBox(type == 'posts' ? _postsBox : _reelsBox);
      final item = box.get(postId);
      
      if (item == null) {
        return 'Item not found';
      }

      List currentLikes = List.from(item['like'] ?? []);
      
      if (currentLikes.contains(uid)) {
        currentLikes.remove(uid);
      } else {
        currentLikes.add(uid);
      }

      item['like'] = currentLikes;
      await box.put(postId, item);
      
      return 'success';
    } catch (e) {
      return e.toString();
    }
  }

  // Follow/Unfollow User
  Future<void> toggleFollow({
    required String targetUserId,
    required String currentUserId,
  }) async {
    try {
      final box = _getBox(_usersBox);
      final currentUserData = box.get(currentUserId);
      final targetUserData = box.get(targetUserId);
      
      if (currentUserData == null || targetUserData == null) {
        throw exceptions('User not found');
      }

      List following = List.from(currentUserData['following'] ?? []);
      List followers = List.from(targetUserData['followers'] ?? []);

      if (following.contains(targetUserId)) {
        // Unfollow
        following.remove(targetUserId);
        followers.remove(currentUserId);
      } else {
        // Follow
        following.add(targetUserId);
        followers.add(currentUserId);
      }

      currentUserData['following'] = following;
      targetUserData['followers'] = followers;

      await box.put(currentUserId, currentUserData);
      await box.put(targetUserId, targetUserData);
    } catch (e) {
      throw exceptions('Failed to toggle follow: $e');
    }
  }

  // Get all posts
  Future<List<Map<String, dynamic>>> getAllPosts() async {
    try {
      final box = _getBox(_postsBox);
      final posts = <Map<String, dynamic>>[];
      
      for (var key in box.keys) {
        final post = box.get(key);
        if (post != null) {
          posts.add(Map<String, dynamic>.from(post));
        }
      }
      
      // Sort by time (newest first)
      posts.sort((a, b) {
        try {
          final timeA = DateTime.parse(a['time'] ?? DateTime.now().toIso8601String());
          final timeB = DateTime.parse(b['time'] ?? DateTime.now().toIso8601String());
          return timeB.compareTo(timeA);
        } catch (e) {
          // If parsing fails, maintain original order
          return 0;
        }
      });
      
      return posts;
    } catch (e) {
      return [];
    }
  }

  // Get all reels
  Future<List<Map<String, dynamic>>> getAllReels() async {
    try {
      final box = _getBox(_reelsBox);
      final reels = <Map<String, dynamic>>[];
      
      for (var key in box.keys) {
        final reel = box.get(key);
        if (reel != null) {
          reels.add(Map<String, dynamic>.from(reel));
        }
      }
      
      // Sort by time (newest first)
      reels.sort((a, b) {
        try {
          final timeA = DateTime.parse(a['time'] ?? DateTime.now().toIso8601String());
          final timeB = DateTime.parse(b['time'] ?? DateTime.now().toIso8601String());
          return timeB.compareTo(timeA);
        } catch (e) {
          // If parsing fails, maintain original order
          return 0;
        }
      });
      
      return reels;
    } catch (e) {
      return [];
    }
  }

  // Get user posts
  Future<List<Map<String, dynamic>>> getUserPosts(String userId) async {
    try {
      final box = _getBox(_postsBox);
      final posts = <Map<String, dynamic>>[];
      
      for (var key in box.keys) {
        final post = box.get(key);
        if (post != null && post['uid'] == userId) {
          posts.add(Map<String, dynamic>.from(post));
        }
      }
      
      // Sort by time (newest first)
      posts.sort((a, b) {
        try {
          final timeA = DateTime.parse(a['time'] ?? DateTime.now().toIso8601String());
          final timeB = DateTime.parse(b['time'] ?? DateTime.now().toIso8601String());
          return timeB.compareTo(timeA);
        } catch (e) {
          // If parsing fails, maintain original order
          return 0;
        }
      });
      
      return posts;
    } catch (e) {
      return [];
    }
  }

  // Watch posts for changes (returns ValueListenable)
  ValueListenable<Box> watchPosts() {
    return _getBox(_postsBox).listenable();
  }

  // Watch reels for changes
  ValueListenable<Box> watchReels() {
    return _getBox(_reelsBox).listenable();
  }

  // Watch users for changes
  ValueListenable<Box> watchUsers() {
    return _getBox(_usersBox).listenable();
  }

  // Get all users
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final box = _getBox(_usersBox);
      final users = <Map<String, dynamic>>[];
      
      for (var key in box.keys) {
        final user = box.get(key);
        if (user != null) {
          final userData = Map<String, dynamic>.from(user);
          userData['uid'] = key; // Add the user ID to the data
          users.add(userData);
        }
      }
      
      return users;
    } catch (e) {
      return [];
    }
  }

  // Search users by username
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final allUsers = await getAllUsers();
      final lowercaseQuery = query.toLowerCase();
      
      return allUsers.where((user) {
        final username = (user['username'] ?? '').toString().toLowerCase();
        return username.contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      return [];
    }
  }
}

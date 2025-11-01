import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/data/local_service/local_auth.dart';
import 'package:flutter_application_1/data/model/usermodel.dart';
import 'package:flutter_application_1/util/exeption.dart';

class Firebase_Firestor {
  final LocalDatabase _database = LocalDatabase();
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> CreateUser({
    required String email,
    required String username,
    required String bio,
    required String profile,
  }) async {
    final userId = await _auth.getCurrentUserId();
    if (userId == null) {
      throw exceptions('User not authenticated');
    }
    
    await _database.createUser(
      uid: userId,
      email: email,
      username: username,
      bio: bio,
      profile: profile,
    );
    return true;
  }

  Future<Usermodel> getUser({String? UID}) async {
    try {
      final currentUserId = await _auth.getCurrentUserId();
      if (currentUserId == null) {
        throw exceptions('User not authenticated');
      }
      
      return await _database.getUser(
        UID: UID,
        currentUserId: currentUserId,
      );
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<bool> CreatePost({
    required String postImage,
    required String caption,
    required String location,
  }) async {
    try {
      final currentUserId = await _auth.getCurrentUserId();
      if (currentUserId == null) {
        throw exceptions('User not authenticated');
      }
      
      await _database.createPost(
        postImage: postImage,
        caption: caption,
        location: location,
        currentUserId: currentUserId,
      );
      return true;
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<bool> CreatReels({
    required String video,
    required String caption,
  }) async {
    try {
      final currentUserId = await _auth.getCurrentUserId();
      if (currentUserId == null) {
        throw exceptions('User not authenticated');
      }
      
      await _database.createReels(
        video: video,
        caption: caption,
        currentUserId: currentUserId,
      );
      return true;
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<bool> Comments({
    required String comment,
    required String type,
    required String uidd,
  }) async {
    try {
      final currentUserId = await _auth.getCurrentUserId();
      if (currentUserId == null) {
        throw exceptions('User not authenticated');
      }
      
      await _database.addComment(
        comment: comment,
        type: type,
        itemId: uidd,
        currentUserId: currentUserId,
      );
      return true;
    } catch (e) {
      throw exceptions(e.toString());
    }
  }

  Future<String> like({
    required List like,
    required String type,
    required String uid,
    required String postId,
  }) async {
    try {
      return await _database.toggleLike(
        like: like,
        type: type,
        uid: uid,
        postId: postId,
      );
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> flollow({
    required String uid,
  }) async {
    try {
      final currentUserId = await _auth.getCurrentUserId();
      if (currentUserId == null) {
        throw exceptions('User not authenticated');
      }
      
      await _database.toggleFollow(
        targetUserId: uid,
        currentUserId: currentUserId,
      );
    } catch (e) {
      print(e.toString());
    }
  }
}

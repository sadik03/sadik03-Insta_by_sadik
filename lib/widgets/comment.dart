import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/firebase_service/firestor.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/util/image_cached.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';

class Comment extends StatefulWidget {
  String type;
  String uid;
  Comment(this.type, this.uid, {super.key});

  @override
  State<Comment> createState() => _CommentState();
}

class _CommentState extends State<Comment> {
  final comment = TextEditingController();
  final LocalDatabase _database = LocalDatabase();
  bool islodaing = false;
  List<Map<String, dynamic>> _comments = [];

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    final comments = await _database.getComments(
      type: widget.type,
      itemId: widget.uid,
    );
    setState(() {
      _comments = comments;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(25.r),
        topRight: Radius.circular(25.r),
      ),
      child: Container(
        color: Colors.white,
        height: 200.h,
        child: Stack(
          children: [
            Positioned(
              top: 8.h,
              left: 140.w,
              child: Container(width: 100.w, height: 3.h, color: Colors.black),
            ),
            ValueListenableBuilder(
              valueListenable: _database.watchUsers(), // Watch for changes
              builder: (context, box, widget) {
                _loadComments();
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: ListView.builder(
                    itemBuilder: (context, index) {
                      if (_comments.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return comment_item(_comments[index]);
                    },
                    itemCount: _comments.length,
                  ),
                );
              },
            ),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: Container(
                height: 60.h,
                width: double.infinity,
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      height: 45.h,
                      width: 260.w,
                      child: TextField(
                        controller: comment,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        setState(() {
                          islodaing = true;
                        });
                        if (comment.text.isNotEmpty) {
                          await Firebase_Firestor().Comments(
                            comment: comment.text,
                            type: widget.type,
                            uidd: widget.uid,
                          );
                          await _loadComments(); // Reload comments
                        }
                        setState(() {
                          islodaing = false;
                          comment.clear();
                        });
                      },
                      child: islodaing
                          ? SizedBox(
                              width: 10.w,
                              height: 10.h,
                              child: const CircularProgressIndicator(),
                            )
                          : const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget comment_item(final snapshot) {
    final profileImage = snapshot['profileImage'] ?? '';
    return ListTile(
      leading: ClipOval(
        child: SizedBox(
          height: 35.h,
          width: 35.w,
          child: profileImage.isNotEmpty
              ? (profileImage.startsWith('http')
                    ? CachedImage(profileImage)
                    : Image.file(File(profileImage), fit: BoxFit.cover))
              : Container(color: Colors.grey, child: Icon(Icons.person)),
        ),
      ),
      title: Text(
        snapshot['username'] ?? '',
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      subtitle: Text(
        snapshot['comment'] ?? '',
        style: TextStyle(fontSize: 13.sp, color: Colors.black),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/firebase_service/firestor.dart';
import 'package:flutter_application_1/data/local_service/local_auth.dart';
import 'package:flutter_application_1/util/image_cached.dart';
import 'package:flutter_application_1/widgets/comment.dart';
import 'package:flutter_application_1/widgets/like_animation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';

class PostWidget extends StatefulWidget {
  final snapshot;
  PostWidget(this.snapshot, {super.key});

  @override
  State<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends State<PostWidget> {
  @override
  bool isAnimating = false;
  String user = '';
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final userId = await _auth.getCurrentUserId();
    setState(() {
      user = userId ?? '';
    });
  }

  String _formatPostTime(dynamic timeData) {
    try {
      DateTime dateTime;
      
      if (timeData is String) {
        // Try to parse ISO string
        dateTime = DateTime.parse(timeData);
      } else if (timeData != null && timeData.toString().isNotEmpty) {
        // Handle other formats or try to parse as string
        dateTime = DateTime.parse(timeData.toString());
      } else {
        // Fallback to current time if no valid time data
        dateTime = DateTime.now();
      }
      
      // Use simple date formatting instead of formatDate package
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    } catch (e) {
      // If parsing fails, return a default message
      print('Error formatting time: $e, timeData: $timeData, type: ${timeData.runtimeType}');
      return 'Unknown date';
    }
  }

  Widget build(BuildContext context) {
    // Debug print the snapshot data
    try {
      print('PostWidget snapshot type: ${widget.snapshot.runtimeType}');
      print('PostWidget snapshot keys: ${widget.snapshot.keys}');
      if (widget.snapshot['time'] != null) {
        print('Time data: ${widget.snapshot['time']}, type: ${widget.snapshot['time'].runtimeType}');
      }
    } catch (e) {
      print('Error debugging snapshot: $e');
    }
    
    return Column(
      children: [
        Container(
          width: 375.w,
          height: 54.h,
          color: Colors.white,
          child: Center(
            child: ListTile(
              leading: ClipOval(
                child: SizedBox(
                  width: 35.w,
                  height: 35.h,
                  child: CachedImage(widget.snapshot['profileImage']),
                ),
              ),
              title: Text(
                widget.snapshot['username'],
                style: TextStyle(fontSize: 13.sp),
              ),
              subtitle: Text(
                widget.snapshot['location'],
                style: TextStyle(fontSize: 11.sp),
              ),
              trailing: const Icon(Icons.more_horiz),
            ),
          ),
        ),
        GestureDetector(
          onDoubleTap: () {
            Firebase_Firestor().like(
              like: widget.snapshot['like'],
              type: 'posts',
              uid: user,
              postId: widget.snapshot['postId'],
            );
            setState(() {
              isAnimating = true;
            });
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 375.w,
                height: 375.h,
                child: CachedImage(widget.snapshot['postImage']),
              ),
              AnimatedOpacity(
                duration: Duration(milliseconds: 200),
                opacity: isAnimating ? 1 : 0,
                child: LikeAnimation(
                  child: Icon(Icons.favorite, size: 100.w, color: Colors.red),
                  isAnimating: isAnimating,
                  duration: Duration(milliseconds: 400),
                  iconlike: false,
                  End: () {
                    setState(() {
                      isAnimating = false;
                    });
                  },
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 375.w,
          color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 14.h),
              Row(
                children: [
                  SizedBox(width: 14.w),
                  LikeAnimation(
                    child: IconButton(
                      onPressed: () {
                        Firebase_Firestor().like(
                          like: widget.snapshot['like'],
                          type: 'posts',
                          uid: user,
                          postId: widget.snapshot['postId'],
                        );
                      },
                      icon: Icon(
                        widget.snapshot['like'].contains(user)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: widget.snapshot['like'].contains(user)
                            ? Colors.red
                            : Colors.black,
                        size: 24.w,
                      ),
                    ),
                    isAnimating: widget.snapshot['like'].contains(user),
                  ),
                  SizedBox(width: 17.w),
                  GestureDetector(
                    onTap: () {
                      showBottomSheet(
                        backgroundColor: Colors.transparent,
                        context: context,
                        builder: (context) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: MediaQuery.of(context).viewInsets.bottom,
                            ),
                            child: DraggableScrollableSheet(
                              maxChildSize: 0.6,
                              initialChildSize: 0.6,
                              minChildSize: 0.2,
                              builder: (context, scrollController) {
                                return Comment(
                                  'posts',
                                  widget.snapshot['postId'],
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                    child: Image.asset('images/comment.webp', height: 28.h),
                  ),
                  SizedBox(width: 17.w),
                  Image.asset('images/send.jpg', height: 28.h),
                  const Spacer(),
                  Padding(
                    padding: EdgeInsets.only(right: 15.w),
                    child: Image.asset('images/save.png', height: 28.h),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: 30.w, top: 4.h, bottom: 8.h),
                child: Text(
                  widget.snapshot['like'].length.toString(),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.snapshot['username'] +
                            ' :  ' +
                            widget.snapshot['caption'],
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 15.w, top: 20.h, bottom: 8.h),
                child: Text(
                  _formatPostTime(widget.snapshot['time']),
                  style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

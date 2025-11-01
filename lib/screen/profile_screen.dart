import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/firebase_service/firestor.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/data/local_service/local_auth.dart';
import 'package:flutter_application_1/data/model/usermodel.dart';
import 'package:flutter_application_1/screen/post_screen.dart';
import 'package:flutter_application_1/util/image_cached.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  String Uid;
  ProfileScreen({super.key, required this.Uid});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final LocalDatabase _database = LocalDatabase();
  final LocalAuthentication _auth = LocalAuthentication();
  int post_lenght = 0;
  bool yourse = false;
  List following = [];
  bool follow = false;
  List<Map<String, dynamic>> _posts = [];

  @override
  void initState() {
    super.initState();
    getdata();
    _checkIfYourProfile();
    _loadPosts();
  }

  Future<void> _checkIfYourProfile() async {
    final currentUserId = await _auth.getCurrentUserId();
    if (widget.Uid == currentUserId) {
      setState(() {
        yourse = true;
      });
    }
  }

  Future<void> getdata() async {
    final currentUserId = await _auth.getCurrentUserId();
    if (currentUserId == null) return;

    final user = await _database.getUser(currentUserId: currentUserId);
    following = user.following;
    if (following.contains(widget.Uid)) {
      setState(() {
        follow = true;
      });
    }
  }

  Future<void> _loadPosts() async {
    try {
      final posts = await _database.getUserPosts(widget.Uid);
      if (mounted) {
        setState(() {
          _posts = posts;
          post_lenght = posts.length;
        });
      }
    } catch (e) {
      print('Error loading posts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: FutureBuilder(
                  future: Firebase_Firestor().getUser(UID: widget.Uid),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Head(snapshot.data!);
                  },
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _database.watchPosts(),
                builder: (context, box, widget) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _loadPosts();
                  });

                  if (_posts.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(top: 50.h),
                          child: Column(
                            children: [
                              Icon(Icons.grid_on, size: 60, color: Colors.grey),
                              SizedBox(height: 16.h),
                              Text(
                                'No posts yet',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final post = _posts[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => PostScreen(post),
                            ),
                          );
                        },
                        child:
                            post['postImage'] != null &&
                                post['postImage'].toString().isNotEmpty
                            ? (post['postImage'].toString().startsWith('http')
                                  ? CachedImage(post['postImage'])
                                  : Image.file(
                                      File(post['postImage']),
                                      fit: BoxFit.cover,
                                    ))
                            : Container(color: Colors.grey),
                      );
                    }, childCount: post_lenght),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 4,
                          mainAxisSpacing: 4,
                        ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: non_constant_identifier_names
  Widget Head(Usermodel user) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
                child: ClipOval(
                  child: SizedBox(
                    width: 80.w,
                    height: 80.h,
                    child: CachedImage(user.profile),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 35.w),
                      Text(
                        post_lenght.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(width: 53.w),
                      Text(
                        user.followers.length.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(width: 70.w),
                      Text(
                        user.following.length.toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      SizedBox(width: 30.w),
                      Text('Posts', style: TextStyle(fontSize: 13.sp)),
                      SizedBox(width: 25.w),
                      Text('Followers', style: TextStyle(fontSize: 13.sp)),
                      SizedBox(width: 19.w),
                      Text('Following', style: TextStyle(fontSize: 13.sp)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.username,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5.h),
                Text(
                  user.bio,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Visibility(
            visible: !follow,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: GestureDetector(
                onTap: () {
                  if (yourse == false) {
                    Firebase_Firestor().flollow(uid: widget.Uid);
                    setState(() {
                      follow = true;
                    });
                  }
                },
                child: Container(
                  alignment: Alignment.center,
                  height: 30.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: yourse ? Colors.white : Colors.blue,
                    borderRadius: BorderRadius.circular(5.r),
                    border: Border.all(
                      color: yourse ? Colors.grey.shade400 : Colors.blue,
                    ),
                  ),
                  child: yourse
                      ? Text('Edit Your Profile')
                      : Text('Follow', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ),
          Visibility(
            visible: follow,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Firebase_Firestor().flollow(uid: widget.Uid);
                        setState(() {
                          follow = false;
                        });
                      },
                      child: Container(
                        alignment: Alignment.center,
                        height: 30.h,
                        width: 100.w,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(5.r),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text('Unfollow'),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      height: 30.h,
                      width: 100.w,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text(
                        'Message',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5.h),
          SizedBox(
            width: double.infinity,
            height: 30.h,
            child: const TabBar(
              unselectedLabelColor: Colors.grey,
              labelColor: Colors.black,
              indicatorColor: Colors.black,
              tabs: [
                Icon(Icons.grid_on),
                Icon(Icons.video_collection),
                Icon(Icons.person),
              ],
            ),
          ),
          SizedBox(height: 5.h),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/screen/post_screen.dart';
import 'package:flutter_application_1/screen/profile_screen.dart';
import 'package:flutter_application_1/util/image_cached.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'dart:io';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final search = TextEditingController();
  final LocalDatabase _database = LocalDatabase();
  bool show = true;
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    if (_isLoading) return;
    
    _isLoading = true;
    try {
      final posts = await _database.getAllPosts();
      if (mounted) {
        setState(() {
          _posts = posts;
        });
      }
    } catch (e) {
      print('Error loading posts: $e');
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        show = true;
      });
      return;
    }
    
    final users = await _database.searchUsers(query);
    setState(() {
      _searchResults = users;
      show = false;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SearchBox(),
            if (show)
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
                          padding: EdgeInsets.only(top: 100.h),
                          child: Column(
                            children: [
                              Icon(Icons.explore_outlined, size: 60, color: Colors.grey),
                              SizedBox(height: 16.h),
                              Text(
                                'No posts to explore',
                                style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final post = _posts[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => PostScreen(post),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.grey,
                            ),
                            child: post['postImage'] != null && post['postImage'].toString().isNotEmpty
                                ? (post['postImage'].toString().startsWith('http')
                                    ? CachedImage(post['postImage'])
                                    : Image.file(File(post['postImage']), fit: BoxFit.cover))
                                : Container(color: Colors.grey),
                          ),
                        );
                      },
                      childCount: _posts.length,
                    ),
                    gridDelegate: SliverQuiltedGridDelegate(
                      crossAxisCount: 3,
                      mainAxisSpacing: 3,
                      crossAxisSpacing: 3,
                      pattern: const [
                        QuiltedGridTile(2, 1),
                        QuiltedGridTile(2, 2),
                        QuiltedGridTile(1, 1),
                        QuiltedGridTile(1, 1),
                        QuiltedGridTile(1, 1),
                      ],
                    ),
                  );
                },
              ),
            if (!show)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 5.h),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (_searchResults.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final user = _searchResults[index];
                      return Column(
                        children: [
                          SizedBox(height: 10.h),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) =>
                                    ProfileScreen(Uid: user['uid']),
                              ));
                            },
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 23.r,
                                  backgroundImage: user['profile'] != null && user['profile'].toString().isNotEmpty
                                      ? (user['profile'].toString().startsWith('http')
                                          ? NetworkImage(user['profile'])
                                          : FileImage(File(user['profile'])) as ImageProvider)
                                      : null,
                                  child: user['profile'] == null || user['profile'].toString().isEmpty
                                      ? Icon(Icons.person)
                                      : null,
                                ),
                                SizedBox(width: 15.w),
                                Text(user['username'] ?? ''),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                    childCount: _searchResults.length,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  SliverToBoxAdapter SearchBox() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        child: Container(
          width: double.infinity,
          height: 36.h,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.all(
              Radius.circular(10.r),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: Colors.black,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      _searchUsers(value);
                    },
                    controller: search,
                    decoration: const InputDecoration(
                      hintText: 'Search User',
                      hintStyle: TextStyle(color: Colors.black),
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

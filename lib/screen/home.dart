import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/widgets/post_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocalDatabase _database = LocalDatabase();
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    if (_isLoading) return; // Prevent multiple simultaneous loads
    
    _isLoading = true;
    try {
      print('Loading posts from database...');
      final posts = await _database.getAllPosts();
      print('Loaded ${posts.length} posts');
      for (int i = 0; i < posts.length && i < 3; i++) {
        print('Post $i: ${posts[i].keys}');
        if (posts[i]['time'] != null) {
          print('Post $i time: ${posts[i]['time']}, type: ${posts[i]['time'].runtimeType}');
        }
      }
      if (mounted) {
        setState(() {
          _posts = posts;
        });
      }
    } catch (e) {
      print('Error loading posts: $e');
      print('Stack trace: ${StackTrace.current}');
    } finally {
      _isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: SizedBox(
          width: 105.w,
          height: 28.h,
          child: Image.asset('images/instagram.jpg'),
        ),
        leading: Image.asset('images/camera.jpg'),
        actions: [
          const Icon(
            Icons.favorite_border_outlined,
            color: Colors.black,
            size: 25,
          ),
          Image.asset('images/send.jpg'),
        ],
        backgroundColor: const Color(0xffFAFAFA),
      ),
      body: ValueListenableBuilder(
        valueListenable: _database.watchPosts(),
        builder: (context, box, widget) {
          // Reload posts when database changes (debounced)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadPosts();
          });
          
          if (_posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 16.h),
                  Text(
                    'No posts yet',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Share your first post!',
                    style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade400),
                  ),
                ],
              ),
            );
          }
          
          return CustomScrollView(
            slivers: [
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return PostWidget(_posts[index]);
                  },
                  childCount: _posts.length,
                ),
              )
            ],
          );
        },
      ),
    );
  }
}

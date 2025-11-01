import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/local_service/local_auth.dart';
import 'package:flutter_application_1/screen/add_screen.dart';
import 'package:flutter_application_1/screen/explore.dart';
import 'package:flutter_application_1/screen/home.dart';
import 'package:flutter_application_1/screen/profile_screen.dart';
import 'package:flutter_application_1/screen/reelsScreen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Navigations_Screen extends StatefulWidget {
  const Navigations_Screen({super.key});

  @override
  State<Navigations_Screen> createState() => _Navigations_ScreenState();
}

int _currentIndex = 0;

class _Navigations_ScreenState extends State<Navigations_Screen> {
  late PageController pageController;
  final LocalAuthentication _auth = LocalAuthentication();
  String? _currentUserId;
  
  @override
  void initState() {
    super.initState();
    pageController = PageController();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final userId = await _auth.getCurrentUserId();
    setState(() {
      _currentUserId = userId;
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    pageController.dispose();
  }

  onPageChanged(int page) {
    setState(() {
      _currentIndex = page;
    });
  }

  navigationTapped(int page) {
    pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Container(
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey,
          currentIndex: _currentIndex,
          onTap: navigationTapped,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: '',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.camera),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'images/instagram-reels-icon.png',
                height: 20.h,
              ),
              label: '',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: '',
            ),
          ],
        ),
      ),
      body: _currentUserId == null
          ? const Center(child: CircularProgressIndicator())
          : PageView(
              controller: pageController,
              onPageChanged: onPageChanged,
              children: [
                HomeScreen(),
                ExploreScreen(),
                AddScreen(),
                ReelScreen(),
                ProfileScreen(
                  Uid: _currentUserId!,
                ),
              ],
            ),
    );
  }
}

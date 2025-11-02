import 'package:flutter/material.dart';
import 'package:flutter_application_1/auth/mainpage.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() async {
  try {
    print('Starting app initialization...');
    WidgetsFlutterBinding.ensureInitialized();
    print('Flutter binding initialized');
    
    // Initialize local database (Hive)
    print('Initializing database...');
    await LocalDatabase.init();
    print('Database initialized');
    
    // Temporarily disable database clearing to see debug output
    // await DatabaseCleaner.clearAllData();
    
    print('Running app...');
    runApp(const MyApp());
  } catch (e) {
    print('Error in main: $e');
    print('Stack trace: ${StackTrace.current}');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ScreenUtilInit(designSize: Size(375, 812), child: MainPage()),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/screen/reels_edite_Screen.dart';
import 'package:flutter_application_1/util/imagepicker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddReelsScreen extends StatefulWidget {
  const AddReelsScreen({super.key});

  @override
  State<AddReelsScreen> createState() => _AddReelsScreenState();
}

class _AddReelsScreenState extends State<AddReelsScreen> {
  File? _selectedVideo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Automatically open gallery when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pickVideoFromGallery();
    });
  }

  Future<void> _pickVideoFromGallery() async {
    try {
      setState(() {
        _isLoading = true;
      });

      File videoFile = await ImagePickerr().uploadVideo('gallery');
      
      setState(() {
        _selectedVideo = videoFile;
        _isLoading = false;
      });

      // If video is selected, navigate to edit screen
      if (_selectedVideo != null) {
        // ignore: use_build_context_synchronously
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ReelsEditeScreen(_selectedVideo!),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      // If user cancelled or error occurred, go back
      // ignore: use_build_context_synchronously
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Select Video',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: _isLoading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.black),
                  SizedBox(height: 20.h),
                  Text(
                    'Opening gallery...',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.video_library_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 20.h),
                  Text(
                    'Select a video from gallery',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton.icon(
                    onPressed: _pickVideoFromGallery,
                    icon: Icon(Icons.video_library),
                    label: Text('Open Gallery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

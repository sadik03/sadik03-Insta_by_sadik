import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/local_service/local_database.dart';
import 'package:flutter_application_1/widgets/reels_item.dart';

class ReelScreen extends StatefulWidget {
  const ReelScreen({super.key});

  @override
  State<ReelScreen> createState() => _ReelScreenState();
}

class _ReelScreenState extends State<ReelScreen> {
  final LocalDatabase _database = LocalDatabase();
  List<Map<String, dynamic>> _reels = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadReels();
  }

  Future<void> _loadReels() async {
    if (_isLoading) return;
    
    _isLoading = true;
    try {
      print('Loading reels from database...');
      final reels = await _database.getAllReels();
      print('Loaded ${reels.length} reels');
      for (int i = 0; i < reels.length && i < 3; i++) {
        print('Reel $i: ${reels[i].keys}');
        if (reels[i]['time'] != null) {
          print('Reel $i time: ${reels[i]['time']}, type: ${reels[i]['time'].runtimeType}');
        }
      }
      if (mounted) {
        setState(() {
          _reels = reels;
        });
      }
    } catch (e) {
      print('Error loading reels: $e');
      print('Stack trace: ${StackTrace.current}');
    } finally {
      _isLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: _database.watchReels(),
          builder: (context, box, widget) {
            // Reload reels when database changes (debounced)
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadReels();
            });
            
            if (_reels.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.video_library_outlined, size: 60, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No reels yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Create your first reel!',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                    ),
                  ],
                ),
              );
            }
            
            return PageView.builder(
              scrollDirection: Axis.vertical,
              controller: PageController(initialPage: 0, viewportFraction: 1),
              itemBuilder: (context, index) {
                return ReelsItem(_reels[index]);
              },
              itemCount: _reels.length,
            );
          },
        ),
      ),
    );
  }
}

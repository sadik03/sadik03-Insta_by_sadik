import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

class LocalStorage {
  // Save file locally with compression and return the path
  Future<String> saveFile(String category, String userId, File file) async {
    try {
      // Validate file exists
      if (!await file.exists()) {
        throw Exception('File does not exist');
      }

      // Get application documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create category and user directory structure
      final categoryDir = Directory('${directory.path}/$category/$userId');

      if (!await categoryDir.exists()) {
        await categoryDir.create(recursive: true);
      }

      // Generate unique filename
      final uid = Uuid().v4();
      final extension = file.path.split('.').last.toLowerCase();

      // Check if it's an image file that needs compression
      if (['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'].contains(extension)) {
        return await _compressAndSaveImage(file, categoryDir, uid, extension);
      } else {
        // For non-image files (videos), just copy
        final newPath = '${categoryDir.path}/$uid.$extension';
        final newFile = await file.copy(newPath);
        return newFile.path;
      }
    } catch (e) {
      throw Exception('Failed to save file: $e');
    }
  }

  // Compress and save image to prevent decompression errors
  Future<String> _compressAndSaveImage(
    File file,
    Directory categoryDir,
    String uid,
    String extension,
  ) async {
    try {
      // Read the image file
      final bytes = await file.readAsBytes();

      // Decode the image
      img.Image? image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Could not decode image');
      }

      // Resize if image is too large (max 1920px width)
      if (image.width > 1920) {
        image = img.copyResize(image, width: 1920);
      }

      // Compress and encode based on format
      List<int> compressedBytes;
      String finalExtension;

      if (extension == 'png') {
        compressedBytes = img.encodePng(image, level: 6);
        finalExtension = 'png';
      } else {
        // Convert to JPEG for better compression
        compressedBytes = img.encodeJpg(image, quality: 85);
        finalExtension = 'jpg';
      }

      // Save compressed image
      final newPath = '${categoryDir.path}/$uid.$finalExtension';
      final newFile = File(newPath);
      await newFile.writeAsBytes(compressedBytes);

      return newFile.path;
    } catch (e) {
      // If compression fails, fall back to direct copy
      print('Compression failed, using original: $e');
      final newPath = '${categoryDir.path}/$uid.$extension';
      final newFile = await file.copy(newPath);
      return newFile.path;
    }
  }

  // Get file from path
  File getFile(String path) {
    return File(path);
  }

  // Delete file
  Future<bool> deleteFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Get all files in a category
  Future<List<File>> getFilesInCategory(String category, String userId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final categoryDir = Directory('${directory.path}/$category/$userId');

      if (!await categoryDir.exists()) {
        return [];
      }

      final files = categoryDir
          .listSync()
          .where((item) => item is File)
          .map((item) => item as File)
          .toList();

      return files;
    } catch (e) {
      return [];
    }
  }
}

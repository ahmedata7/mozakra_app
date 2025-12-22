import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DownloadService {
  final Dio _dio = Dio();

  /// Download PDF file from [url] and save it with [fileName]
  /// Returns the file path if successful, null otherwise
  Future<String?> downloadPdf({
    required String url,
    required String fileName,
    required Function(int received, int total) onProgress,
  }) async {
    try {
      // Request storage permission (only for mobile platforms)
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          // Try manageExternalStorage for Android 11+
          final manageStatus = await Permission.manageExternalStorage.request();
          if (!manageStatus.isGranted) {
            throw Exception('Storage permission denied');
          }
        }
      }

      // Get download directory
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
        if (directory != null) {
          directory = Directory('${directory.path}/Download');
          if (!await directory.exists()) {
            await directory.create(recursive: true);
          }
        }
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        // For Windows/Desktop
        directory = await getDownloadsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access download directory');
      }

      // Ensure fileName ends with .pdf
      if (!fileName.toLowerCase().endsWith('.pdf')) {
        fileName = '$fileName.pdf';
      }

      final filePath = '${directory.path}/$fileName';

      // Download file
      await _dio.download(
        url,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received, total);
          }
        },
      );

      return filePath;
    } catch (e) {
      debugPrint('Download error: $e');
      rethrow;
    }
  }

  /// Get downloads directory (for desktop platforms)
  Future<Directory?> getDownloadsDirectory() async {
    if (Platform.isWindows) {
      final userProfile = Platform.environment['USERPROFILE'];
      if (userProfile != null) {
        return Directory('$userProfile\\Downloads');
      }
    } else if (Platform.isMacOS) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        return Directory('$home/Downloads');
      }
    } else if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home != null) {
        return Directory('$home/Downloads');
      }
    }
    return null;
  }
}


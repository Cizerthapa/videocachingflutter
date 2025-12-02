import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class VideoCacheService {
  static final VideoCacheService _instance = VideoCacheService._internal();
  factory VideoCacheService() => _instance;
  VideoCacheService._internal();

  final Dio _dio = Dio();
  final Map<String, String> _cacheMap = {};
  late Directory _cacheDirectory;
  final int _maxCacheSizeMB = 500;

  Future<void> initialize() async {
    _cacheDirectory = await getApplicationDocumentsDirectory();
    _cacheDirectory = Directory(path.join(_cacheDirectory.path, 'video_cache'));

    if (!await _cacheDirectory.exists()) {
      await _cacheDirectory.create(recursive: true);
    }

    await _loadCacheMap();
  }

  Future<void> _loadCacheMap() async {
    try {
      final files = await _cacheDirectory.list().toList();
      for (var file in files) {
        if (file is File && file.path.endsWith('.mp4')) {
          final fileName = path.basenameWithoutExtension(file.path);
          final parts = fileName.split('_');
          if (parts.length >= 2) {
            final videoUrl = parts.sublist(0, parts.length - 1).join('_');
            _cacheMap[videoUrl] = file.path;
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading cache: $e');
    }
  }

  Future<String?> getCachedVideoPath(String videoUrl) async {
    return _cacheMap[videoUrl];
  }

  Future<bool> isVideoCached(String videoUrl) async {
    final cachedPath = _cacheMap[videoUrl];
    if (cachedPath != null) {
      final file = File(cachedPath);
      return await file.exists();
    }
    return false;
  }

  Future<void> cacheVideo(
    String videoUrl, {
    void Function(int, int)? onProgress,
  }) async {
    if (await isVideoCached(videoUrl)) {
      return;
    }

    try {
      final fileName =
          '${_generateFileName(videoUrl)}_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final cacheFile = File(path.join(_cacheDirectory.path, fileName));

      // Create the file
      await cacheFile.create(recursive: true);

      // Download the video
      await _dio.download(
        videoUrl,
        cacheFile.path,
        onReceiveProgress: onProgress,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          maxRedirects: 5,
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      // Verify the file was downloaded
      if (await cacheFile.exists()) {
        final fileSize = await cacheFile.length();
        if (fileSize > 0) {
          _cacheMap[videoUrl] = cacheFile.path;
          await _cleanupCache();
        } else {
          await cacheFile.delete();
          throw Exception('Downloaded file is empty');
        }
      }
    } catch (e) {
      debugPrint('Error caching video: $e');
      rethrow;
    }
  }

  String _generateFileName(String url) {
    // Create a safe filename from URL
    final uri = Uri.parse(url);
    final fileName = uri.pathSegments.isNotEmpty
        ? uri.pathSegments.last
        : 'video';

    // Remove query parameters and extension
    var cleanName = fileName.split('?').first;
    cleanName = cleanName.replaceAll(RegExp(r'[^\w\s-]'), '_');

    // Limit length
    if (cleanName.length > 50) {
      cleanName = cleanName.substring(0, 50);
    }

    return cleanName;
  }

  Future<void> _cleanupCache() async {
    try {
      // Get all cache files
      final files = await _cacheDirectory.list().toList();
      final cacheFiles = <File>[];

      for (var file in files) {
        if (file is File && file.path.endsWith('.mp4')) {
          cacheFiles.add(file);
        }
      }

      // Sort by modification time (oldest first)
      cacheFiles.sort((a, b) {
        return a.lastModifiedSync().compareTo(b.lastModifiedSync());
      });

      // Calculate total size
      double totalSize = 0;
      final fileSizes = <File, double>{};

      for (var file in cacheFiles) {
        final size = await file.length() / (1024 * 1024);
        fileSizes[file] = size;
        totalSize += size;
      }

      // Remove oldest files if cache is too large
      while (totalSize > _maxCacheSizeMB && cacheFiles.isNotEmpty) {
        final oldestFile = cacheFiles.removeAt(0);
        final fileSize = fileSizes[oldestFile] ?? 0;

        // Remove from cache map
        final urlToRemove = _cacheMap.entries
            .firstWhere(
              (entry) => entry.value == oldestFile.path,
              orElse: () => const MapEntry('', ''),
            )
            .key;

        if (urlToRemove.isNotEmpty) {
          _cacheMap.remove(urlToRemove);
        }

        // Delete the file
        await oldestFile.delete();
        totalSize -= fileSize;
      }
    } catch (e) {
      debugPrint('Error cleaning cache: $e');
    }
  }

  Future<void> clearCache() async {
    try {
      if (await _cacheDirectory.exists()) {
        await _cacheDirectory.delete(recursive: true);
      }
      _cacheMap.clear();
      await initialize();
    } catch (e) {
      debugPrint('Error clearing cache: $e');
    }
  }

  Future<double> getCacheSize() async {
    try {
      if (!await _cacheDirectory.exists()) {
        return 0;
      }

      double totalSize = 0;
      final files = await _cacheDirectory.list().toList();

      for (var file in files) {
        if (file is File) {
          totalSize += await file.length();
        }
      }

      return totalSize / (1024 * 1024);
    } catch (e) {
      debugPrint('Error getting cache size: $e');
      return 0;
    }
  }

  Future<int> getCachedVideoCount() async {
    try {
      if (!await _cacheDirectory.exists()) {
        return 0;
      }

      int count = 0;
      final files = await _cacheDirectory.list().toList();

      for (var file in files) {
        if (file is File && file.path.endsWith('.mp4')) {
          count++;
        }
      }

      return count;
    } catch (e) {
      debugPrint('Error getting cached video count: $e');
      return 0;
    }
  }

  Future<void> deleteCachedVideo(String videoUrl) async {
    try {
      final cachedPath = _cacheMap[videoUrl];
      if (cachedPath != null) {
        final file = File(cachedPath);
        if (await file.exists()) {
          await file.delete();
        }
        _cacheMap.remove(videoUrl);
      }
    } catch (e) {
      debugPrint('Error deleting cached video: $e');
    }
  }
}

import 'dart:async';
import 'dart:io' as io;
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider/path_provider.dart';

class VideoCacheHelper {
  static const _keyPrefix = 'video_cache_';
  static const expirationMinutes = 24 * 60; // 24 hours instead of 30 minutes

  static final GetStorage _storage = GetStorage(_keyPrefix);
  static const key = 'customCacheKey';
  static final CacheManager _cacheManager = CacheManager(
    Config(
      key,
      // ❗ How long a file is considered "fresh".
      // After 24 hours, it's marked as "stale" and can be re-downloaded.
      stalePeriod: const Duration(hours: 24),

      // ❗ Maximum number of cached videos allowed.
      // Increased from 10 to 50 videos for better performance
      maxNrOfCacheObjects: 50,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileSystem: IOFileSystem(key),
      fileService: HttpFileService(),
    ),
  );

  /// Returns local file if valid cache exists, otherwise null
  static Future<FileInfo?> getValidCachedVideo(String url) async {
    final storageKey = '$_keyPrefix$url';
    final timestampStr = _storage.read<String>(storageKey);

    if (timestampStr != null) {
      final timestamp = DateTime.tryParse(timestampStr);
      if (timestamp != null &&
          DateTime.now().difference(timestamp).inMinutes < expirationMinutes) {
        final cachedFile = await _cacheManager.getFileFromCache(storageKey);
        if (cachedFile != null) {
          return cachedFile;
        }
      }
    }

    return null;
  }

  /// Downloads video and stores timestamp with priority queue
  static Future<FileInfo> downloadAndCacheVideo(String url, {int priority = 1}) async {
    final storageKey = '$_keyPrefix$url';
    final fileInfo = await _cacheManager.downloadFile(url, key: storageKey);

    _storage.write(storageKey, DateTime.now().toIso8601String());
    return fileInfo;
  }

  /// Batch preload multiple videos in the background
  static Future<void> preloadVideos(List<String> urls) async {
    final futures = <Future>[];
    for (int i = 0; i < urls.length && i < 5; i++) { // Limit to 5 concurrent downloads
      final url = urls[i];
      if (await getValidCachedVideo(url) == null) {
        futures.add(downloadAndCacheVideo(url, priority: i + 1));
      }
    }
    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
  }

  /// Clears all expired videos manually
  static Future<void> clearExpiredVideos() async {
    try {
      final allKeys = _storage.getKeys().toList();
      final List<String> validPaths = [];

      for (final key in allKeys) {
        final file = await _cacheManager.getFileFromCache(key);
        if (file != null) {
          // Keep track of valid files
          validPaths.add(file.file.path);
        } else {
          // If not in cache, remove the timestamp
          await _storage.remove(key);
        }
      }

      // Read actual files from the cache directory
      final cacheDir = await getTemporaryDirectory();
      final cachePath = '${cacheDir.path}/$key/';
      final dir = io.Directory(cachePath);

      if (await dir.exists()) {
        final List<FileSystemEntity> allFiles = dir.listSync();

        // Delete files not in validPaths list
        for (final file in allFiles) {
          if (!validPaths.contains(file.path)) {
            await file.delete();
          }
        }
      }
    } catch (e) {
      return;
    }
  }

  /// Clears all video cache and related timestamp storage
  static Future<void> clearAllCache() async {
    try {
      // Delete all files from the cache directory
      final cacheDir = await getTemporaryDirectory();
      final cachePath = '${cacheDir.path}/$key/';
      final dir = io.Directory(cachePath);

      if (await dir.exists()) {
        final files = dir.listSync();
        for (final file in files) {
          try {
            await file.delete();
          } catch (e) {
            return;
          }
        }
      }

      // Clear all storage keys
      final allKeys = List<String>.from(_storage.getKeys());
      for (final key in allKeys) {
        await _storage.remove(key);
      }
    } catch (e) {
      return;
    }
  }
}

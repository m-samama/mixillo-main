import 'dart:async';
import 'dart:collection';
import 'package:shortzz/common/service/video_cache_helper/video_cache_helper.dart';
import 'package:shortzz/common/manager/logger.dart';

class VideoPreloaderService {
  static final VideoPreloaderService _instance = VideoPreloaderService._internal();
  static VideoPreloaderService get instance => _instance;
  
  VideoPreloaderService._internal();

  final Queue<String> _preloadQueue = Queue<String>();
  final Set<String> _preloadingUrls = <String>{};
  final Set<String> _preloadedUrls = <String>{};
  
  bool _isPreloading = false;
  static const int maxConcurrentPreloads = 3;
  static const int maxQueueSize = 20;

  /// Add video URL to preload queue
  void addToPreloadQueue(String videoUrl) {
    if (_preloadedUrls.contains(videoUrl) || _preloadingUrls.contains(videoUrl)) {
      return; // Already preloaded or preloading
    }

    if (_preloadQueue.length >= maxQueueSize) {
      _preloadQueue.removeFirst(); // Remove oldest item
    }

    _preloadQueue.add(videoUrl);
    _startPreloading();
  }

  /// Add multiple videos to preload queue with priority
  void addBatchToPreloadQueue(List<String> videoUrls, {bool highPriority = false}) {
    for (final url in videoUrls) {
      if (!_preloadedUrls.contains(url) && !_preloadingUrls.contains(url)) {
        if (highPriority) {
          // Add to front of queue for high priority
          _preloadQueue.addFirst(url);
        } else {
          _preloadQueue.add(url);
        }
      }
    }

    // Limit queue size
    while (_preloadQueue.length > maxQueueSize) {
      _preloadQueue.removeFirst();
    }

    _startPreloading();
  }

  /// Start preloading process
  Future<void> _startPreloading() async {
    if (_isPreloading || _preloadQueue.isEmpty) return;

    _isPreloading = true;
    final List<Future<void>> preloadTasks = [];

    // Start up to maxConcurrentPreloads concurrent downloads
    for (int i = 0; i < maxConcurrentPreloads && _preloadQueue.isNotEmpty; i++) {
      final url = _preloadQueue.removeFirst();
      preloadTasks.add(_preloadSingleVideo(url));
    }

    if (preloadTasks.isNotEmpty) {
      await Future.wait(preloadTasks);
    }

    _isPreloading = false;

    // Continue preloading if there are more items in queue
    if (_preloadQueue.isNotEmpty) {
      _startPreloading();
    }
  }

  /// Preload a single video
  Future<void> _preloadSingleVideo(String url) async {
    if (_preloadingUrls.contains(url) || _preloadedUrls.contains(url)) {
      return;
    }

    _preloadingUrls.add(url);

    try {
      // Check if already cached
      final cached = await VideoCacheHelper.getValidCachedVideo(url);
      if (cached != null) {
        _preloadedUrls.add(url);
        Loggers.info('🎯 VIDEO ALREADY CACHED: $url');
      } else {
        // Download and cache
        await VideoCacheHelper.downloadAndCacheVideo(url, priority: 2);
        _preloadedUrls.add(url);
        Loggers.success('✅ VIDEO PRELOADED: $url');
      }
    } catch (e) {
      Loggers.error('❌ PRELOAD FAILED: $url - $e');
    } finally {
      _preloadingUrls.remove(url);
    }
  }

  /// Check if video is preloaded
  bool isVideoPreloaded(String url) {
    return _preloadedUrls.contains(url);
  }

  /// Get preload status
  Map<String, dynamic> getPreloadStatus() {
    return {
      'queueSize': _preloadQueue.length,
      'preloadingCount': _preloadingUrls.length,
      'preloadedCount': _preloadedUrls.length,
      'isPreloading': _isPreloading,
    };
  }

  /// Clear preload data
  void clearPreloadData() {
    _preloadQueue.clear();
    _preloadingUrls.clear();
    _preloadedUrls.clear();
    _isPreloading = false;
  }

  /// Preload videos based on user's feed data
  void preloadFeedVideos(List<dynamic> posts) {
    final videoUrls = <String>[];
    
    for (final post in posts) {
      final videoUrl = post?.video?.toString();
      if (videoUrl != null && videoUrl.isNotEmpty) {
        videoUrls.add(videoUrl);
      }
    }

    if (videoUrls.isNotEmpty) {
      addBatchToPreloadQueue(videoUrls.take(10).toList(), highPriority: true);
      Loggers.info('🔄 ADDED ${videoUrls.length} FEED VIDEOS TO PRELOAD QUEUE');
    }
  }
}

import 'dart:async';
import 'dart:io';
import 'package:shortzz/common/manager/logger.dart';

enum NetworkQuality { poor, good, excellent }
enum ConnectionType { none, mobile, wifi }

class NetworkQualityDetector {
  static final NetworkQualityDetector _instance = NetworkQualityDetector._internal();
  static NetworkQualityDetector get instance => _instance;
  
  NetworkQualityDetector._internal();

  NetworkQuality _currentQuality = NetworkQuality.good;
  ConnectionType _connectionType = ConnectionType.none;
  Timer? _qualityCheckTimer;

  NetworkQuality get currentQuality => _currentQuality;
  ConnectionType get connectionType => _connectionType;

  /// Initialize network quality monitoring
  void initialize() {
    _startQualityMonitoring();
  }

  /// Start periodic network quality checks
  void _startQualityMonitoring() {
    _qualityCheckTimer?.cancel();
    _qualityCheckTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkNetworkQuality();
    });
    
    // Initial check
    _checkNetworkQuality();
  }

  /// Check current network quality
  Future<void> _checkNetworkQuality() async {
    try {
      final stopwatch = Stopwatch()..start();
      
      // Test connection to a reliable server
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      
      stopwatch.stop();
      
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        final latency = stopwatch.elapsedMilliseconds;
        
        // Determine quality based on latency
        if (latency < 100) {
          _currentQuality = NetworkQuality.excellent;
        } else if (latency < 300) {
          _currentQuality = NetworkQuality.good;
        } else {
          _currentQuality = NetworkQuality.poor;
        }
        
        _connectionType = ConnectionType.wifi; // Assume wifi for now
        
        Loggers.info('🌐 Network Quality: ${_currentQuality.name} (${latency}ms)');
      } else {
        _currentQuality = NetworkQuality.poor;
        _connectionType = ConnectionType.none;
      }
    } catch (e) {
      _currentQuality = NetworkQuality.poor;
      _connectionType = ConnectionType.none;
      Loggers.error('Network quality check failed: $e');
    }
  }

  /// Get recommended video quality based on network
  String getRecommendedVideoQuality() {
    switch (_currentQuality) {
      case NetworkQuality.excellent:
        return 'high';
      case NetworkQuality.good:
        return 'medium';
      case NetworkQuality.poor:
        return 'low';
    }
  }

  /// Get recommended preload count based on network
  int getRecommendedPreloadCount() {
    switch (_currentQuality) {
      case NetworkQuality.excellent:
        return 5;
      case NetworkQuality.good:
        return 3;
      case NetworkQuality.poor:
        return 1;
    }
  }

  /// Get recommended cache duration based on network
  Duration getRecommendedCacheDuration() {
    switch (_currentQuality) {
      case NetworkQuality.excellent:
        return const Duration(hours: 24);
      case NetworkQuality.good:
        return const Duration(hours: 12);
      case NetworkQuality.poor:
        return const Duration(hours: 6);
    }
  }

  /// Should use adaptive streaming
  bool shouldUseAdaptiveStreaming() {
    return _currentQuality == NetworkQuality.poor;
  }

  /// Dispose resources
  void dispose() {
    _qualityCheckTimer?.cancel();
  }
}

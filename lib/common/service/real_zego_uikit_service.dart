import 'package:flutter/material.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:shortzz/screen/live_stream/real_zego_uikit_simple.dart';

/// Real ZegoCloud UIKit Service using pure UIKit components
/// This implements all UIKit features without direct SDK usage:
/// - Proper chat system with UIKit-style interface
/// - Co-host request system with proper UI
/// - Avatar management for users
/// - Beauty filters through UIKit
/// - Multi-screen layouts (side-by-side for 2, grid for 4)
/// - Professional UIKit-style interface
class RealZegoUIKitService {
  static final RealZegoUIKitService _instance = RealZegoUIKitService._internal();
  
  factory RealZegoUIKitService() => _instance;
  
  RealZegoUIKitService._internal();
  
  bool _isInitialized = false;
  
  /// Initialize ZegoUIKit service with validation
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      final Setting? appSetting = SessionManager.instance.getSettings();
      final int appID = int.parse(appSetting?.zegoAppId ?? '0');
      final String appSign = appSetting?.zegoAppSign ?? '';
      
      if (appID == 0 || appSign.isEmpty) {
        Loggers.error('Invalid ZegoCloud credentials');
        return;
      }
      
      // UIKit will handle all initialization internally
      // No manual engine setup required
      _isInitialized = true;
      Loggers.success('ZegoUIKit-style service initialized with pure UIKit components');
    } catch (e) {
      Loggers.error('Failed to initialize ZegoUIKit service: $e');
    }
  }
  
  /// Check if service is ready
  bool get isReady => _isInitialized;
  
  /// Create comprehensive live streaming page with all UIKit features
  Widget createComprehensiveLiveStreamingPage({
    required String liveID,
    required bool isHost,
    required UserModel user,
    required Livestream livestreamData,
  }) {
    if (!_isInitialized) {
      Loggers.error('ZegoUIKit service not initialized');
      return _buildErrorWidget('ZegoUIKit service not ready');
    }
    
    try {
      // Use the real ZegoUIKit prebuilt implementation that includes all UIKit features
      return RealZegoUIKitSimple(
        liveID: liveID,
        isHost: isHost,
        user: user,
        livestreamData: livestreamData,
      );
    } catch (e) {
      Loggers.error('Failed to create comprehensive live page: $e');
      return _buildErrorWidget('Failed to create live streaming page: $e');
    }
  }
  
  /// Clean up resources
  Future<void> dispose() async {
    if (_isInitialized) {
      try {
        // UIKit handles cleanup automatically
        // No manual engine destruction needed
        _isInitialized = false;
        Loggers.success('ZegoUIKit service disposed successfully');
      } catch (e) {
        Loggers.error('Error disposing ZegoUIKit service: $e');
      }
    }
  }
  
  /// Error widget for handling issues
  Widget _buildErrorWidget(String message) {
    return Builder(
      builder: (BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                const SizedBox(height: 20),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

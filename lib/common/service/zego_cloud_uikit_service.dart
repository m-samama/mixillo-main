import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:shortzz/screen/live_stream/real_zego_uikit_simple.dart';

/// ZegoCloud UIKit Service - Centralized management for ZegoCloud features
/// This service initializes and provides access to ZegoCloud UIKit functionality
class ZegoCloudUIKitService {
  static final ZegoCloudUIKitService _instance = ZegoCloudUIKitService._internal();
  
  factory ZegoCloudUIKitService() => _instance;
  
  ZegoCloudUIKitService._internal();
  
  bool _isInitialized = false;
  
  /// Initialize ZegoCloud UIKit with app settings
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      Setting? appSetting = SessionManager.instance.getSettings();
      int appId = int.parse(appSetting?.zegoAppId ?? '0');
      String appSign = appSetting?.zegoAppSign ?? '';
      
      if (appId == 0 || appSign.isEmpty) {
        Loggers.error('ZegoCloud UIKit initialization failed: Invalid app ID or app sign');
        return;
      }
      
      // UIKit handles all initialization internally
      // No need for manual ZegoExpressEngine initialization
      _isInitialized = true;
      Loggers.success('ZegoCloud UIKit initialized successfully with UIKit components');
      
    } on MissingPluginException catch (e) {
      Loggers.error('ZegoCloud UIKit plugin missing: ${e.message}');
    } catch (e) {
      Loggers.error('ZegoCloud UIKit initialization error: $e');
    }
  }

  /// Check if UIKit is initialized and ready to use
  bool get isReady => _isInitialized;
  
  /// Create a ZegoCloud UIKit Live Streaming Page with all features
  Widget createLiveStreamingPage({
    required String liveID,
    required bool isHost,
    required UserModel user,
    required Livestream livestreamData,
    bool enableBeauty = true,
    bool enablePK = true,
  }) {
    if (!_isInitialized) {
      Loggers.error('ZegoCloud UIKit not initialized. Please call initialize() first.');
      return _buildErrorWidget('ZegoCloud UIKit not initialized');
    }
    
    try {
      // Import and use the real ZegoUIKit prebuilt implementation
      return RealZegoUIKitSimple(
        liveID: liveID,
        isHost: isHost,
        user: user,
        livestreamData: livestreamData,
      );
    } catch (e) {
      Loggers.error('Failed to create ZegoCloud UIKit Live Streaming page: $e');
      return _buildErrorWidget('Failed to create live streaming page');
    }
  }
  
  /// Join a live stream as an audience member
  Future<void> joinLivestream({
    required String liveID, 
    required UserModel user,
    required Livestream livestreamData,
  }) async {
    if (!_isInitialized) {
      Loggers.error('ZegoCloud UIKit not initialized. Please call initialize() first.');
      return;
    }
    
    try {
      Get.to(() => createLiveStreamingPage(
        liveID: liveID,
        isHost: false,
        user: user,
        livestreamData: livestreamData,
        enableBeauty: true,
        enablePK: true,
      ));
      
      Loggers.success('Joined livestream as audience: $liveID');
    } catch (e) {
      Loggers.error('Failed to join livestream: $e');
    }
  }
  
  /// Beauty effects are now handled entirely by ZegoUIKit prebuilt components
  /// No manual configuration needed - UIKit provides built-in beauty controls
  void updateBeautyEffects({
    int whitenIntensity = 50,
    int smoothIntensity = 60, 
    int sharpenIntensity = 40,
    int rednessIntensity = 20,
  }) {
    Loggers.info('Beauty effects are managed by ZegoUIKit built-in controls');
    // UIKit handles beauty effects through its own interface
    // Users can access beauty controls through the prebuilt UI
  }

  /// Gifts and custom commands are handled by ZegoUIKit signaling plugin
  /// No manual implementation needed
  void sendGift({
    required String targetUserID,
    required String giftName,
    required int giftValue,
    String? giftIcon,
  }) {
    Loggers.info('Gifts are handled by ZegoUIKit signaling system');
    // UIKit with signaling plugin handles gift sending automatically
    // Custom gift implementations should use the signaling plugin APIs
  }
  
  /// Clean up resources when service is no longer needed
  Future<void> dispose() async {
    if (_isInitialized) {
      try {
        // ZegoUIKit cleanup is handled automatically
        // No manual cleanup required for ZegoUIKitPrebuiltLiveStreaming
        
        _isInitialized = false;
        Loggers.success('ZegoCloud UIKit resources released successfully');
      } catch (e) {
        Loggers.error('Error disposing ZegoCloud UIKit resources: $e');
      }
    }
  }
  
  // Error widget for handling UIKit errors
  Widget _buildErrorWidget(String message) {
    return Builder(
      builder: (context) => Scaffold(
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

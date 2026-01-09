import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/common/service/api/user_service.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/user_model/following_model.dart';
import 'package:shortzz/utilities/firebase_const.dart';

/// Smart PK Controller for managing live followers and PK invitations
/// Integrates with existing Firebase and follower systems
class SmartPKController extends BaseController {
  static SmartPKController get instance => Get.find<SmartPKController>();
  
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final UserService _userService = UserService.instance;
  
  // Observable lists for UI
  RxList<Following> liveFollowing = <Following>[].obs;
  RxList<UserModel> availableStreamers = <UserModel>[].obs;
  RxBool isLoading = false.obs;
  
  // Streams for real-time updates
  StreamSubscription<QuerySnapshot>? _liveStreamsListener;
  Timer? _refreshTimer;
  
  @override
  void onInit() {
    super.onInit();
    _startRealTimeTracking();
  }
  
  @override
  void onClose() {
    _liveStreamsListener?.cancel();
    _refreshTimer?.cancel();
    super.onClose();
  }
  
  /// Start real-time tracking of live followers
  void _startRealTimeTracking() {
    _trackLiveStreams();
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchLiveFollowers();
    });
  }
  
  /// Track live streams in real-time using Firebase
  void _trackLiveStreams() {
    _liveStreamsListener = _db
        .collection(FirebaseConst.liveStreams)
        .snapshots()
        .listen((snapshot) {
      _fetchLiveFollowers();
    });
  }
  
  /// Get followers who are currently live streaming
  Future<void> _fetchLiveFollowers() async {
    try {
      isLoading.value = true;
      
      final currentUserId = SessionManager.instance.getUserID();
      
      // Get user's following list using correct method
      final followingUsers = await _userService.fetchMyFollowing(
        lastItemId: 0,
        userId: currentUserId,
      );
      
      List<Following> tempLiveFollowing = [];
      
      // Check which followers are currently live
      for (var following in followingUsers) {
        final userId = following.toUserId;
        if (userId == null) continue;
        
        try {
          // Check if user has active live stream
          final liveStreamDoc = await _db
              .collection(FirebaseConst.liveStreams)
              .doc('$userId')
              .get();
              
          if (liveStreamDoc.exists) {
            final liveData = liveStreamDoc.data();
            final isDummyLive = liveData?['isDummyLive'] ?? 0;
            
            // Only include real live streams (not dummy)
            if (isDummyLive == 0) {
              tempLiveFollowing.add(following);
            }
          }
        } catch (e) {
          // Skip this user if error occurs
          continue;
        }
      }
      
      // Update live followers list
      liveFollowing.value = tempLiveFollowing;
      
    } catch (e) {
      print('Error fetching live followers: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  /// Send PK invitation to a specific user
  Future<void> sendPKInvitation(String targetUserId, String targetUserName) async {
    try {
      // TODO: Implement PK invitation logic with ZegoCloud
      // This would typically involve:
      // 1. Sending invitation through ZegoCloud SDK
      // 2. Storing invitation status in Firebase
      // 3. Updating UI state
      
      print('Sending PK invitation to: $targetUserName ($targetUserId)');
      
    } catch (e) {
      print('Error sending PK invitation: $e');
    }
  }

  /// Cancel PK invitation
  Future<void> cancelPKInvitation(String targetUserId) async {
    try {
      // TODO: Implement PK invitation cancellation
      print('Cancelling PK invitation to: $targetUserId');
    } catch (e) {
      print('Error cancelling PK invitation: $e');
    }
  }

  /// Manual refresh of live followers
  Future<void> refreshLiveFollowers() async {
    await _fetchLiveFollowers();
  }

  // Getters for UI
  int get liveFollowersCount => liveFollowing.length;
  
  bool isUserLive(String userId) {
    return liveFollowing.any((follower) => follower.toUserId.toString() == userId);
  }

  /// Get live followers for UI display
  List<Following> get getLiveFollowers => liveFollowing.toList();
  
  /// Check if controller is currently loading
  bool get isLoadingData => isLoading.value;
}

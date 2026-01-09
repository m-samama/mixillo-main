import 'package:get/get.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'dart:async';

/// Real-time Live Stream Controller
/// Manages stream state, viewers, co-hosts, and real-time updates
class LiveStreamController extends GetxController {
  // Stream State
  final RxBool isLive = false.obs;
  final RxInt viewerCount = 0.obs;
  final RxInt totalGiftsReceived = 0.obs;
  final RxInt totalCoinsReceived = 0.obs;
  final RxInt totalLikesReceived = 0.obs; // NEW: Track likes
  final RxString streamDuration = '00:00'.obs;
  
  // Users Management
  final RxList<UserModel> onlineViewers = <UserModel>[].obs;
  final RxList<UserModel> coHosts = <UserModel>[].obs;
  final RxList<UserModel> moderators = <UserModel>[].obs;
  final RxSet<String> mutedUsers = <String>{}.obs;
  final RxSet<String> blockedUsers = <String>{}.obs; // NEW: Track blocked users
  
  // Stream Data
  late String liveID;
  late UserModel currentUser;
  late bool isHost;
  
  Timer? _streamTimer;
  DateTime? streamStartTime;

  @override
  void onInit() {
    super.onInit();
    _initializeRealTimeListeners();
  }

  void initialize(String liveID, UserModel user, bool isHost) {
    this.liveID = liveID;
    this.currentUser = user;
    this.isHost = isHost;
    
    if (isHost) {
      _startStream();
    } else {
      _joinStream();
    }
  }

  void _initializeRealTimeListeners() {
    // Listen to ZEGO room user list changes for real viewer count
    ZegoUIKit().getUserListStream().listen((users) {
      viewerCount.value = users.length;
      
      // Update online viewers from ZEGO users
      onlineViewers.clear();
      for (var user in users) {
        if (user.id != currentUser.data?.id?.toString()) {
          final userModel = UserModel(
            data: User(
              id: int.tryParse(user.id),
              fullname: user.name,
              username: user.name.toLowerCase(),
            ),
          );
          onlineViewers.add(userModel);
        }
      }
      
      Loggers.info('📊 Updated viewer count: ${viewerCount.value}');
    });

    // Simple room state monitoring (simplified to avoid API issues)
    // Real implementation would use proper ZEGO room state callbacks
    Timer.periodic(const Duration(seconds: 5), (timer) {
      // Update isLive based on viewer count as a simple check
      if (isHost && viewerCount.value > 0) {
        isLive.value = true;
      }
    });

    // React to viewer count changes
    ever(onlineViewers, (_) {
      viewerCount.value = onlineViewers.length;
    });
  }

  void _startStream() {
    isLive.value = true;
    streamStartTime = DateTime.now();
    _startStreamTimer();
    Loggers.success('🔴 Stream started successfully');
  }

  void _joinStream() {
    // Add current user to viewers
    if (!onlineViewers.any((viewer) => viewer.data?.id == currentUser.data?.id)) {
      onlineViewers.add(currentUser);
    }
    Loggers.info('👁️ Joined stream as viewer');
  }

  void _startStreamTimer() {
    _streamTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (streamStartTime != null) {
        final duration = DateTime.now().difference(streamStartTime!);
        final minutes = duration.inMinutes.toString().padLeft(2, '0');
        final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
        streamDuration.value = '$minutes:$seconds';
      }
    });
  }

  // User Management
  void addCoHost(UserModel user) {
    if (!coHosts.any((host) => host.data?.id == user.data?.id)) {
      coHosts.add(user);
      onlineViewers.removeWhere((viewer) => viewer.data?.id == user.data?.id);
      Loggers.success('👑 ${user.data?.fullname} added as co-host');
    }
  }

  void removeCoHost(UserModel user) {
    coHosts.removeWhere((host) => host.data?.id == user.data?.id);
    if (!onlineViewers.any((viewer) => viewer.data?.id == user.data?.id)) {
      onlineViewers.add(user);
    }
    Loggers.info('📤 ${user.data?.fullname} removed from co-hosts');
  }

  void addModerator(UserModel user) {
    if (!moderators.any((mod) => mod.data?.id == user.data?.id)) {
      moderators.add(user);
      Loggers.success('🛡️ ${user.data?.fullname} promoted to moderator');
    }
  }

  void muteUser(String userId) {
    mutedUsers.add(userId);
    final user = onlineViewers.firstWhereOrNull((u) => u.data?.id == userId);
    Loggers.warning('🔇 ${user?.data?.fullname ?? "User"} muted');
  }

  void unmuteUser(String userId) {
    mutedUsers.remove(userId);
    final user = onlineViewers.firstWhereOrNull((u) => u.data?.id == userId);
    Loggers.info('🔊 ${user?.data?.fullname ?? "User"} unmuted');
  }

  // Gift & Coin Management
  void receiveGift(int giftValue, int coinValue) {
    totalGiftsReceived.value += 1;
    totalCoinsReceived.value += coinValue;
  }

  // NEW: Likes Management
  void receiveLike() {
    totalLikesReceived.value += 1;
    Loggers.info('❤️ Received like! Total: ${totalLikesReceived.value}');
  }

  void receiveLikes(int count) {
    totalLikesReceived.value += count;
    Loggers.info('💕 Received $count likes! Total: ${totalLikesReceived.value}');
  }

  // NEW: Enhanced User Management
  void blockUser(String userId) {
    blockedUsers.add(userId);
    mutedUsers.add(userId); // Also mute when blocked
    final user = onlineViewers.firstWhereOrNull((u) => u.data?.id?.toString() == userId);
    Loggers.warning('🚫 ${user?.data?.fullname ?? "User"} blocked and removed');
    
    // Remove from viewers and co-hosts
    onlineViewers.removeWhere((viewer) => viewer.data?.id?.toString() == userId);
    coHosts.removeWhere((host) => host.data?.id?.toString() == userId);
  }

  void unblockUser(String userId) {
    blockedUsers.remove(userId);
    mutedUsers.remove(userId);
    final user = onlineViewers.firstWhereOrNull((u) => u.data?.id?.toString() == userId);
    Loggers.info('✅ ${user?.data?.fullname ?? "User"} unblocked');
  }

  bool isUserBlocked(String userId) {
    return blockedUsers.contains(userId);
  }

  bool isUserModerator(String userId) {
    return moderators.any((mod) => mod.data?.id?.toString() == userId);
  }

  // Stream End
  void endStream() {
    isLive.value = false;
    _streamTimer?.cancel();
    streamStartTime = null;
    streamDuration.value = '00:00';
    Loggers.info('⏹️ Stream ended');
  }

  @override
  void onClose() {
    _streamTimer?.cancel();
    super.onClose();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:zego_uikit/zego_uikit.dart';

// 🎮 ADVANCED PK BATTLE WIDGETS & CONFIG
import 'pk_widgets/config.dart';
import 'pk_widgets/events.dart';

// Real-time controllers
import 'controllers/live_stream_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/gift_controller.dart';
import 'controllers/pk_battle_controller.dart';

// Custom widgets
import 'widgets/tiktok_animations.dart' as TikTokWidgets;

// Modern UI colors
const Color kPrimaryGradientStart = Color(0xFF6B73FF);
const Color kPrimaryGradientEnd = Color(0xFF9B59B6);
const Color kGoldenColor = Color(0xFFFFD700);
const Color kHostColor = Color(0xFFFFD700);
const Color kModeratorColor = Color(0xFF2196F3);

class RealZegoUIKitSimple extends StatefulWidget {
  final String liveID;
  final bool isHost;
  final Livestream? livestreamData;
  final UserModel user;

  const RealZegoUIKitSimple({
    super.key,
    required this.liveID,
    required this.isHost,
    this.livestreamData,
    required this.user,
  });

  @override
  State<RealZegoUIKitSimple> createState() => _RealZegoUIKitSimpleState();
}

class _RealZegoUIKitSimpleState extends State<RealZegoUIKitSimple> {
  // Controllers
  late final LiveStreamController liveController;
  late final ChatController chatController;
  late final GiftController giftController;
  late final PKBattleController pkController;
  
  // 🎮 PK BATTLE EVENTS & STATE
  PKEvents? pkEvents;
  
  // Like animations
  final List<Widget> _activeAnimations = [];
  int _likeCount = 0;
  Timer? _likeResetTimer;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _requestPermissions();
  }

  void _initializeControllers() {
    // Initialize all controllers
    liveController = Get.put(LiveStreamController(), tag: widget.liveID);
    chatController = Get.put(ChatController(), tag: widget.liveID);
    giftController = Get.put(GiftController(), tag: widget.liveID);
    pkController = Get.put(PKBattleController(), tag: widget.liveID);
    
    // Initialize with user data
    liveController.initialize(widget.liveID, widget.user, widget.isHost);
    chatController.initialize(widget.user, widget.isHost);
    giftController.initialize(widget.user, widget.isHost);
    pkController.initialize(widget.user);
    
    // Initialize PK Events
    pkEvents = PKEvents(
      liveID: widget.liveID,
      isHost: widget.isHost,
      user: widget.user,
    );
  }

  @override
  void dispose() {
    pkEvents?.dispose();
    _likeResetTimer?.cancel();
    
    // Clean up controllers
    Get.delete<LiveStreamController>(tag: widget.liveID);
    Get.delete<ChatController>(tag: widget.liveID);
    Get.delete<GiftController>(tag: widget.liveID);
    Get.delete<PKBattleController>(tag: widget.liveID);
    
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [Permission.camera, Permission.microphone].request();
  }

  @override
  Widget build(BuildContext context) {
    // Get proper ZEGO credentials from SessionManager
    final Setting? appSetting = SessionManager.instance.getSettings();
    final int appID = int.parse(appSetting?.zegoAppId ?? '0');
    final String appSign = appSetting?.zegoAppSign ?? '';
    
    if (appID == 0 || appSign.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Configuration Error')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text('ZEGO credentials not configured properly'),
              SizedBox(height: 8),
              Text('Please check your app settings'),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      body: Stack(
        children: [
          // Main ZEGO Live Streaming Widget
          SafeArea(
            child: ZegoUIKitPrebuiltLiveStreaming(
              appID: appID,
              appSign: appSign,
              userID: widget.user.data?.id?.toString() ?? '',
              userName: widget.user.data?.fullname ?? 'Unknown',
              liveID: widget.liveID,
              config: widget.isHost 
                  ? _buildModernHostConfig()
                  : _buildModernAudienceConfig(),
              events: _buildAdvancedLiveStreamingEvents(),
            ),
          ),
          
          // TikTok-style floating animations overlay
          ..._activeAnimations,
          
          // Modern stats overlay for streamers
          if (widget.isHost) _buildStreamerStatsOverlay(),
          
          // Gift animations overlay
          Obx(() => Stack(
            children: giftController.activeAnimations.map((animation) => 
              TikTokWidgets.GiftAnimation(
                giftEmoji: animation.gift.emoji,
                color: animation.gift.color,
                onAnimationComplete: () {
                  giftController.activeAnimations.removeWhere((a) => a.id == animation.id);
                },
              )
            ).toList(),
          )),
        ],
      ),
    );
  }

  // 🏠 MODERN HOST CONFIGURATION - PROFESSIONAL UI
  ZegoUIKitPrebuiltLiveStreamingConfig _buildModernHostConfig() {
    final config = ZegoUIKitPrebuiltLiveStreamingConfig.host(
      plugins: [ZegoUIKitSignalingPlugin()],
    );

    // 🎮 PK BATTLE CONFIGURATION
    config.pkBattle = pkConfig();

    // 🎤 CO-HOST MANAGEMENT (up to 10 co-hosts)
    config.coHost.maxCoHostCount = 10;

    // 🎯 MODERN BOTTOM MENU - NO GIFTS FOR STREAMERS
    config.bottomMenuBar.hostButtons = [
      ZegoMenuBarButtonName.toggleMicrophoneButton,
      ZegoMenuBarButtonName.toggleCameraButton,
      ZegoMenuBarButtonName.coHostControlButton,
    ];

    // 🎮 PROFESSIONAL EXTEND BUTTONS FOR STREAMERS
    config.bottomMenuBar.hostExtendButtons = [
      _buildModernChatControlButton(),
      _buildModernPKBattleButton(),
      _buildModernStreamStatsButton(),
    ];

    // 💬 ADVANCED CHAT SYSTEM
    config.inRoomMessage.visible = true;
    config.inRoomMessage.itemBuilder = _buildModernChatMessage;
    
    // 📋 MEMBER LIST CONFIGURATION
    config.memberList.showFakeUser = false;
    
    // 🎥 MODERN AUDIO/VIDEO VIEW WITH REAL AVATARS
    config.audioVideoView.showUserNameOnView = true;
    config.audioVideoView.showAvatarInAudioMode = true;
    config.audioVideoView.showSoundWavesInAudioMode = true;
    config.audioVideoView.foregroundBuilder = _buildModernForeground;
    config.avatarBuilder = _buildRealProfileAvatar;

    return config;
  }

  ZegoUIKitPrebuiltLiveStreamingConfig _buildModernAudienceConfig() {
    final config = ZegoUIKitPrebuiltLiveStreamingConfig.audience(
      plugins: [ZegoUIKitSignalingPlugin()],
    );

    // 🎮 PK BATTLE viewing configuration
    config.pkBattle = pkConfig();

    // 🎤 Audience interaction controls
    config.bottomMenuBar.audienceButtons = [
      ZegoMenuBarButtonName.toggleMicrophoneButton,
      ZegoMenuBarButtonName.coHostControlButton,
    ];

    // 🎁 MODERN BUTTONS FOR VIEWERS - GIFTS, LIKES, CHAT
    config.bottomMenuBar.audienceExtendButtons = [
      _buildModernGiftButton(),
      _buildModernLikeButton(),
      _buildModernChatQuickButton(),
    ];

    // 💬 Chat for audience with moderation
    config.inRoomMessage.visible = true;
    config.inRoomMessage.itemBuilder = _buildModernChatMessage;
    
    // 🎥 MODERN AUDIO/VIDEO VIEW WITH REAL AVATARS
    config.audioVideoView.showUserNameOnView = true;
    config.audioVideoView.showAvatarInAudioMode = true;
    config.audioVideoView.foregroundBuilder = _buildModernForeground;
    config.avatarBuilder = _buildRealProfileAvatar;

    return config;
  }

  // ✨ MODERN BUTTON BUILDERS
  ZegoMenuBarExtendButton _buildModernChatControlButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showChatControlSheet,
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [kPrimaryGradientStart, kPrimaryGradientEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: kPrimaryGradientStart.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.chat_bubble_outline, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildModernPKBattleButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showPKBattleMenu,
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF8E53)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF6B35).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.sports_martial_arts, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildModernStreamStatsButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showStreamStatsSheet,
        child: Obx(() => Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF667eea).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.analytics, color: Colors.white, size: 20),
              if (giftController.totalGiftsReceived.value > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${giftController.totalGiftsReceived.value}',
                      style: const TextStyle(color: Colors.white, fontSize: 8),
                    ),
                  ),
                ),
            ],
          ),
        )),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildModernGiftButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showGiftSheet,
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF5F6D).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.card_giftcard, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildModernLikeButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _sendTikTokLike,
        child: Obx(() => Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF0844), Color(0xFFFFB199)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF0844).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.favorite, color: Colors.white, size: 20),
              if (_likeCount > 0)
                Positioned(
                  right: 2,
                  top: 2,
                  child: TikTokWidgets.AnimatedLikeCounter(
                    count: _likeCount,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        )),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildModernChatQuickButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showChatQuickActions,
        child: Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF11998e).withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.forum, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  // REAL PROFILE AVATAR BUILDER
  Widget _buildRealProfileAvatar(BuildContext context, Size size, ZegoUIKitUser? user, Map<String, dynamic> extraInfo) {
    if (user == null) return Container();

    final isHost = user.id == widget.user.data?.id?.toString();
    final isModerator = chatController.isUserModerator(user.id);

    String? profileImageUrl;
    if (isHost) {
      profileImageUrl = widget.user.data?.profilePhoto;
    } else {
      // For other users, you might fetch from your user management system
      profileImageUrl = null;
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isHost ? kGoldenColor : (isModerator ? kModeratorColor : Colors.white),
          width: 3,
        ),
        gradient: isHost ? LinearGradient(
          colors: [kGoldenColor, Colors.orange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ) : null,
      ),
      child: CircleAvatar(
        radius: size.width / 2 - 3,
        backgroundColor: Colors.grey[300],
        backgroundImage: profileImageUrl != null && profileImageUrl.isNotEmpty 
            ? NetworkImage(profileImageUrl) 
            : null,
        child: profileImageUrl == null || profileImageUrl.isEmpty
            ? Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: TextStyle(
                  color: isHost ? kGoldenColor : Colors.black,
                  fontSize: size.width / 3,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
    );
  }

  // MODERN FOREGROUND BUILDER
  Widget _buildModernForeground(BuildContext context, Size size, ZegoUIKitUser? user, Map<String, dynamic> extraInfo) {
    if (user == null) return Container();

    final isHost = user.id == widget.user.data?.id?.toString();
    final isModerator = chatController.isUserModerator(user.id);
    final isCoHost = liveController.coHosts.any((host) => host.data?.id == user.id);

    return Stack(
      children: [
        // Mute button for hosts
        if (widget.isHost && !isHost)
          Positioned(
            top: 8,
            left: 8,
            child: GestureDetector(
              onTap: () => _toggleUserMute(user.id),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: chatController.isUserMuted(user.id) ? Colors.red : Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  chatController.isUserMuted(user.id) ? Icons.mic_off : Icons.mic,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),

        // User role indicator
        Positioned(
          top: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isHost 
                    ? [kGoldenColor, Colors.orange]
                    : isModerator 
                        ? [Colors.blue, Colors.blueAccent]
                        : isCoHost 
                            ? [Colors.purple, Colors.purpleAccent]
                            : [Colors.black54, Colors.black87],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              isHost ? 'HOST' : (isModerator ? 'MOD' : (isCoHost ? 'CO-HOST' : 'USER')),
              style: const TextStyle(
                color: Colors.white, 
                fontSize: 10, 
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        // User name with modern styling
        Positioned(
          bottom: 8,
          left: 8,
          right: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              user.name,
              style: TextStyle(
                color: isHost ? kGoldenColor : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.8),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  // MODERN CHAT MESSAGE BUILDER
  Widget _buildModernChatMessage(
    BuildContext context,
    ZegoInRoomMessage message,
    Map<String, dynamic> extraInfo,
  ) {
    final isHost = message.user.id == widget.user.data?.id?.toString();
    final isModerator = chatController.isUserModerator(message.user.id);
    final isMuted = chatController.isUserMuted(message.user.id);

    // Don't show messages from muted users unless you're the host
    if (isMuted && !widget.isHost) return const SizedBox.shrink();

    return GestureDetector(
      onLongPress: () => _showChatMessageActions(context, message),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.6),
              Colors.black.withOpacity(0.4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: isHost 
              ? Border.all(color: kGoldenColor.withOpacity(0.5), width: 1)
              : isModerator 
                  ? Border.all(color: Colors.blue.withOpacity(0.5), width: 1)
                  : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User role icon
            if (isHost)
              const Icon(Icons.star, color: kGoldenColor, size: 16)
            else if (isModerator)
              const Icon(Icons.shield, color: Colors.blue, size: 16),
            
            if (isHost || isModerator) const SizedBox(width: 6),
            
            // Message content
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${message.user.name}: ',
                      style: TextStyle(
                        color: isHost 
                            ? kGoldenColor 
                            : isModerator 
                                ? Colors.blue 
                                : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    TextSpan(
                      text: message.message,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Mute/unmute action for hosts
            if (widget.isHost && !isHost)
              GestureDetector(
                onTap: () => _toggleUserMute(message.user.id),
                child: Icon(
                  isMuted ? Icons.volume_off : Icons.volume_up,
                  color: isMuted ? Colors.red : Colors.green,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // STREAMER STATS OVERLAY
  Widget _buildStreamerStatsOverlay() {
    return Positioned(
      top: 60,
      right: 16,
      child: Obx(() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.black.withOpacity(0.6),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kGoldenColor.withOpacity(0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.visibility, color: kGoldenColor, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${liveController.viewerCount.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.card_giftcard, color: Colors.pink, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${giftController.totalGiftsReceived.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 16),
                const SizedBox(width: 6),
                Text(
                  '${giftController.totalCoinsReceived.value}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.blue, size: 16),
                const SizedBox(width: 6),
                Text(
                  liveController.streamDuration.value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      )),
    );
  }

  // SHEET FUNCTIONS
  void _showChatControlSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '💬 Chat Control',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.person_add, color: Colors.blue),
              title: const Text('Add Moderator', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                _showAddModeratorDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic_off, color: Colors.red),
              title: const Text('Mute User', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                _showMuteUserDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.grey),
              title: const Text('Chat Settings', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                Get.snackbar('Settings', 'Chat settings opened');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPKBattleMenu() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎮 PK Battle',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.shuffle, color: Colors.orange),
              title: const Text('Random Streamer', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Battle with random online streamer', style: TextStyle(color: Colors.grey)),
              onTap: () {
                Get.back();
                pkController.sendRandomPKInvitation();
              },
            ),
            ListTile(
              leading: const Icon(Icons.people, color: Colors.blue),
              title: const Text('Following Streamers', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Choose from who you follow', style: TextStyle(color: Colors.grey)),
              onTap: () {
                Get.back();
                pkController.sendPKToFollowing();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showStreamStatsSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '📊 Stream Statistics',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildStatCard('👁️ Viewers', '${liveController.viewerCount.value}', Colors.blue),
            _buildStatCard('🎁 Gifts Received', '${giftController.totalGiftsReceived.value}', Colors.pink),
            _buildStatCard('💰 Coins Earned', '${giftController.totalCoinsReceived.value}', Colors.amber),
            _buildStatCard('⏱️ Stream Duration', liveController.streamDuration.value, Colors.green),
            _buildStatCard('👑 Co-hosts', '${liveController.coHosts.length}/10', Colors.purple),
          ],
        )),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showGiftSheet() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Obx(() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎁 Send Gifts',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: giftController.availableGifts.length,
              itemBuilder: (context, index) {
                final gift = giftController.availableGifts[index];
                return GestureDetector(
                  onTap: () {
                    Get.back();
                    giftController.sendGift(gift, widget.user);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [gift.color.withOpacity(0.8), gift.color],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: gift.color.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(gift.emoji, style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 4),
                        Text(
                          gift.name,
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${gift.coinValue} coins',
                          style: const TextStyle(color: Colors.white70, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        )),
      ),
    );
  }

  void _sendTikTokLike() {
    setState(() {
      _likeCount++;
    });

    // Add TikTok-style floating heart
    final animation = TikTokWidgets.TikTokLikeAnimation(
      onAnimationComplete: () {
        setState(() {
          _activeAnimations.removeAt(0);
        });
      },
    );

    setState(() {
      _activeAnimations.add(animation);
    });

    // Reset like count after 3 seconds
    _likeResetTimer?.cancel();
    _likeResetTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _likeCount = 0;
        });
      }
    });
  }

  void _showChatQuickActions() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '💬 Chat Actions',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: [
                _buildQuickChatButton('👋', 'Hello!'),
                _buildQuickChatButton('🔥', 'Fire!'),
                _buildQuickChatButton('👏', 'Amazing!'),
                _buildQuickChatButton('❤️', 'Love it!'),
                _buildQuickChatButton('😂', 'LOL'),
                _buildQuickChatButton('🎉', 'Party!'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickChatButton(String emoji, String text) {
    return GestureDetector(
      onTap: () {
        Get.back();
        chatController.sendMessage(text);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _toggleUserMute(String userId) {
    if (chatController.isUserMuted(userId)) {
      chatController.unmuteUser(userId);
    } else {
      chatController.muteUser(userId);
    }
  }

  void _showChatMessageActions(BuildContext context, ZegoInRoomMessage message) {
    if (!widget.isHost) return;
    
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Actions for ${message.user.name}',
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.mic_off, color: Colors.red),
              title: const Text('Mute User', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                _toggleUserMute(message.user.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.shield, color: Colors.blue),
              title: const Text('Make Moderator', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                // Add to moderators
                Get.snackbar('Success', '${message.user.name} promoted to moderator');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddModeratorDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Add Moderator'),
        content: const Text('Feature will show list of users to promote'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showMuteUserDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Mute User'),
        content: const Text('Feature will show list of users to mute'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  ZegoUIKitPrebuiltLiveStreamingEvents _buildAdvancedLiveStreamingEvents() {
    return ZegoUIKitPrebuiltLiveStreamingEvents(
      onEnded: (event, defaultAction) {
        Loggers.info('📺 Live stream ended');
        liveController.endStream();
        defaultAction.call();
        Get.back();
      },
      onError: (event) {
        Loggers.error('❌ Live stream error: ${event.code} - ${event.message}');
        Get.snackbar('Error', 'Live stream error: ${event.message}');
      },
    );
  }
}

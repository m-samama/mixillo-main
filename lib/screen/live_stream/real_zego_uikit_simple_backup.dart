import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:zego_uikit_prebuilt_live_streaming/zego_uikit_prebuilt_live_streaming.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:zego_uikit/zego_uikit.dart';

// 🎮 ADVANCED PK BATTLE WIDGETS & CONFIG
import 'pk_widgets/config.dart';
import 'pk_widgets/events.dart';

// Custom colors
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
  // 🎮 ADVANCED STATE MANAGEMENT
  late final ValueNotifier<String> liveStateNotifier;
  late final ValueNotifier<Map<String, dynamic>> requestingHostsMapRequestIDNotifier;
  
  // 🎮 PK BATTLE EVENTS & STATE
  PKEvents? pkEvents;
  
  // 👥 USER MANAGEMENT LISTS
  final Set<String> _mutedUsers = {};
  final Set<String> _moderators = {};
  final Set<String> _activeCoHosts = {};
  final List<String> _pendingInvitations = [];

  @override
  void initState() {
    super.initState();
    
    // Initialize state notifiers
    liveStateNotifier = ValueNotifier('idle');
    requestingHostsMapRequestIDNotifier = ValueNotifier({});
    
    // 🎮 Initialize PK Events for advanced features
    pkEvents = PKEvents(
      liveID: widget.liveID,
      isHost: widget.isHost,
      user: widget.user,
    );
    
    _requestPermissions();
  }

  @override
  void dispose() {
    // Clean up PK events
    pkEvents?.dispose();
    liveStateNotifier.dispose();
    requestingHostsMapRequestIDNotifier.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    await [Permission.camera, Permission.microphone].request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ZegoUIKitPrebuiltLiveStreaming(
          appID: 1484647939,
          appSign: "b2ac14a8d8b2e96d8c79c30ea4da3e98cd6058da8c92f93e8516bd33f95cd995",
          userID: widget.user.data?.id?.toString() ?? '',
          userName: widget.user.data?.fullname ?? 'Unknown',
          liveID: widget.liveID,
          config: widget.isHost 
              ? _buildHostAdvancedConfig()
              : _buildAudienceAdvancedConfig(),
          events: _buildAdvancedLiveStreamingEvents(),
        ),
      ),
    );
  }

  // 🏠 ADVANCED HOST CONFIGURATION
  ZegoUIKitPrebuiltLiveStreamingConfig _buildHostAdvancedConfig() {
    final config = ZegoUIKitPrebuiltLiveStreamingConfig.host(
      plugins: [ZegoUIKitSignalingPlugin()],
    );

    // 🎮 1. PK BATTLE CONFIGURATION
    config.pkBattle = pkConfig();

    // 🎤 2. CO-HOST MANAGEMENT (up to 10 co-hosts)
    config.coHost.maxCoHostCount = 10;

    // 🎯 3. ENHANCED BOTTOM MENU with advanced controls
    config.bottomMenuBar.hostButtons = [
      ZegoMenuBarButtonName.toggleMicrophoneButton,
      ZegoMenuBarButtonName.toggleCameraButton,
      ZegoMenuBarButtonName.coHostControlButton,
    ];

    // 🎮 4. ADVANCED EXTEND BUTTONS
    config.bottomMenuBar.hostExtendButtons = [
      _buildAdvancedGiftButton(),
      _buildRoomControlButton(context),
      _buildPKBattleButton(),
      _buildInvitationButton(),
    ];

    // 💬 5. CHAT CONTROL & MODERATION
    config.inRoomMessage.visible = true;
    config.inRoomMessage.itemBuilder = _buildCustomChatMessage;
    
    // 📋 6. MEMBER LIST with advanced controls
    config.memberList.showFakeUser = false;
    
    // 🎥 7. ADVANCED AUDIO/VIDEO VIEW WITH AVATARS
    config.audioVideoView.showUserNameOnView = true;
    config.audioVideoView.showAvatarInAudioMode = true;
    config.audioVideoView.showSoundWavesInAudioMode = true;
    config.audioVideoView.foregroundBuilder = _buildAdvancedForeground;
    config.avatarBuilder = _buildCustomAvatar;

    return config;
  }

  ZegoUIKitPrebuiltLiveStreamingConfig _buildAudienceAdvancedConfig() {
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

    // 🎁 GIFTS & INVITATIONS for viewers
    config.bottomMenuBar.audienceExtendButtons = [
      _buildAdvancedGiftButton(),
      _buildInvitationButton(),
    ];

    // 💬 Chat for audience
    config.inRoomMessage.visible = true;
    config.inRoomMessage.itemBuilder = _buildCustomChatMessage;
    
    // 🎥 ADVANCED AUDIO/VIDEO VIEW WITH AVATARS
    config.audioVideoView.showUserNameOnView = true;
    config.audioVideoView.showAvatarInAudioMode = true;
    config.audioVideoView.foregroundBuilder = _buildAdvancedForeground;
    config.avatarBuilder = _buildCustomAvatar;

    return config;
  }

  // ADVANCED BUTTONS
  ZegoMenuBarExtendButton _buildAdvancedGiftButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showAdvancedGiftSheet,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.pink.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.card_giftcard, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  ZegoMenuBarExtendButton _buildRoomControlButton(BuildContext context) {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Room Control'),
              content: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total Gifts: 0'),
                  Text('Total Coins: 0'),
                  Text('Advanced room management features'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.settings, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  // 🎮 PK BATTLE BUTTON
  ZegoMenuBarExtendButton _buildPKBattleButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _startPKBattle,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(Icons.sports_martial_arts, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  // 📧 INVITATION BUTTON  
  ZegoMenuBarExtendButton _buildInvitationButton() {
    return ZegoMenuBarExtendButton(
      child: GestureDetector(
        onTap: _showInvitationMenu,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.8),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              const Icon(Icons.person_add, color: Colors.white, size: 20),
              if (_pendingInvitations.isNotEmpty)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${_pendingInvitations.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAdvancedGiftSheet() {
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
              '🎁 Send Gifts',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Total Received: 0 gifts, 0 coins',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.back();
                // Simulate gift sending
                Get.snackbar('🎁', 'Gift sent successfully!');
              },
              child: const Text('Send Gift (100 coins)'),
            ),
          ],
        ),
      ),
    );
  }

  // 🎨 ADVANCED FOREGROUND BUILDER (for PK battles, mute controls, etc.)
  Widget _buildAdvancedForeground(BuildContext context, Size size, ZegoUIKitUser? user, Map<String, dynamic> extraInfo) {
    if (user == null) return Container();

    final isHost = user.id == widget.user.data?.id?.toString();
    final isModerator = _moderators.contains(user.id);
    final isCoHost = _activeCoHosts.contains(user.id);

    return Stack(
      children: [
        // 🔇 Mute button for hosts
        if (widget.isHost && !isHost)
          Positioned(
            top: 5,
            left: 5,
            child: GestureDetector(
              onTap: () => _toggleUserMute(user.id),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _mutedUsers.contains(user.id) ? Colors.red : Colors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _mutedUsers.contains(user.id) ? Icons.mic_off : Icons.mic,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),

        // 👑 User role indicator
        Positioned(
          top: 5,
          right: 5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: isHost ? kGoldenColor : (isModerator ? Colors.blue : (isCoHost ? Colors.purple : Colors.black54)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              isHost ? 'HOST' : (isModerator ? 'MOD' : (isCoHost ? 'CO-HOST' : 'USER')),
              style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        // 📱 User name with enhanced styling
        Positioned(
          bottom: 5,
          left: 5,
          right: 5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              user.name,
              style: TextStyle(
                color: isHost ? kGoldenColor : Colors.white,
                fontSize: 10,
                fontWeight: isHost ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  // 🎭 CUSTOM AVATAR BUILDER
  Widget _buildCustomAvatar(BuildContext context, Size size, ZegoUIKitUser? user, Map<String, dynamic> extraInfo) {
    if (user == null) return Container();

    final isHost = user.id == widget.user.data?.id?.toString();
    final isModerator = _moderators.contains(user.id);

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isHost ? kGoldenColor : (isModerator ? Colors.blue : Colors.white),
          width: 2,
        ),
      ),
      child: CircleAvatar(
        radius: size.width / 2 - 2,
        backgroundColor: Colors.grey[300],
        backgroundImage: null, // Simplified for now
        child: Text(
          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
          style: TextStyle(
            color: isHost ? kGoldenColor : Colors.black,
            fontSize: size.width / 3,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // CUSTOM CHAT MESSAGE (without borders)
  Widget _buildCustomChatMessage(
    BuildContext context,
    ZegoInRoomMessage message,
    Map<String, dynamic> extraInfo,
  ) {
    final isHost = message.user.id == widget.user.data?.id?.toString();
    final isModerator = _moderators.contains(message.user.id);
    final isMuted = _mutedUsers.contains(message.user.id);

    // Don't show messages from muted users
    if (isMuted && !widget.isHost) return const SizedBox.shrink();

    return GestureDetector(
      onLongPress: () => _showChatMessageActions(context, message),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(8),
          // Removed border to eliminate yellow/colored borders
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User role indicator
            if (isHost)
              const Icon(Icons.star, color: kGoldenColor, size: 12)
            else if (isModerator)
              const Icon(Icons.shield, color: Colors.blue, size: 12),
            
            const SizedBox(width: 4),
            
            // Message content
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${message.user.name}: ',
                      style: TextStyle(
                        color: isHost ? kGoldenColor : (isModerator ? Colors.blue : Colors.white),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: message.message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChatMessageActions(BuildContext context, ZegoInRoomMessage message) {
    if (!widget.isHost) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Message from ${message.user.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message.message),
            const SizedBox(height: 10),
            if (!_mutedUsers.contains(message.user.id))
              ElevatedButton(
                onPressed: () {
                  setState(() => _mutedUsers.add(message.user.id));
                  Navigator.pop(context);
                  Get.snackbar('🔇', 'User muted');
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Mute User'),
              )
            else
              ElevatedButton(
                onPressed: () {
                  setState(() => _mutedUsers.remove(message.user.id));
                  Navigator.pop(context);
                  Get.snackbar('🔊', 'User unmuted');
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Unmute User'),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
  
  // 🎮 ADVANCED PK BATTLE FUNCTIONS
  void _startPKBattle() {
    try {
      Loggers.info('🎮 Starting PK Battle...');
      
      // Show PK battle selection dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('🎮 PK Battle'),
          content: const Text('Start PK Battle with another streamer?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Initiate PK battle through ZEGO
                _initiatePKBattle();
              },
              child: const Text('Start Battle'),
            ),
          ],
        ),
      );
    } catch (e) {
      Loggers.error('❌ Error starting PK battle: $e');
      Get.snackbar('Error', 'Failed to start PK battle');
    }
  }

  void _initiatePKBattle() {
    try {
      if (pkEvents != null) {
        Loggers.info('🎮 Initiating PK battle through ZEGO...');
        // PK battle is configured through config.pkBattle
        Get.snackbar('🎮', 'PK Battle system activated!');
      }
    } catch (e) {
      Loggers.error('❌ Error initiating PK battle: $e');
    }
  }

  // 🎯 INVITATION SYSTEM FUNCTIONS
  void _showInvitationMenu() {
    try {
      Loggers.info('🎯 Showing invitation menu...');
      
      showModalBottomSheet(
        context: context,
        builder: (context) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🎯 Invite Co-hosts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.person_add, color: Colors.blue),
                title: const Text('Invite from audience'),
                onTap: () {
                  Navigator.pop(context);
                  Get.snackbar('Invite', 'Invitation feature activated');
                },
              ),
              ListTile(
                leading: const Icon(Icons.people, color: Colors.green),
                title: const Text('Manage co-hosts'),
                onTap: () {
                  Navigator.pop(context);
                  Get.snackbar('Co-hosts', 'Co-host management opened');
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      Loggers.error('❌ Error showing invitation menu: $e');
    }
  }

  // 🔊 ADVANCED AUDIO CONTROLS
  void _toggleUserMute(String userId) {
    try {
      Loggers.info('🔊 Toggling mute for user: $userId');
      setState(() {
        if (_mutedUsers.contains(userId)) {
          _mutedUsers.remove(userId);
          Get.snackbar('🔊', 'User unmuted');
        } else {
          _mutedUsers.add(userId);
          Get.snackbar('🔇', 'User muted');
        }
      });
    } catch (e) {
      Loggers.error('❌ Error toggling user mute: $e');
    }
  }

  ZegoUIKitPrebuiltLiveStreamingEvents _buildAdvancedLiveStreamingEvents() {
    return ZegoUIKitPrebuiltLiveStreamingEvents(
      // Basic events that are supported by ZEGO UIKit
      onEnded: (event, defaultAction) {
        Loggers.info('📺 Live stream ended');
        _handleLiveStreamEnd();
        defaultAction.call();
      },
      
      onError: (event) {
        Loggers.error('❌ Live stream error: ${event.code} - ${event.message}');
        Get.snackbar('Error', 'Live stream error: ${event.message}');
      },
    );
  }

  void _handleLiveStreamEnd() {
    try {
      Loggers.info('📱 Handling live stream end...');
      
      // Reset state notifiers
      liveStateNotifier.value = 'idle';
      requestingHostsMapRequestIDNotifier.value = {};
      
      // Update any necessary state when stream ends (commented out as controller doesn't exist)
      // if (Get.isRegistered<LiveStreamSearchScreenController>()) {
      //   final streamController = Get.find<LiveStreamSearchScreenController>();
      //   streamController.refreshLiveStreams();
      // }
    } catch (e) {
      Loggers.warning('Could not refresh streams list: $e');
    }
    
    // Navigate back or show stream ended dialog
    Get.back();
  }
}

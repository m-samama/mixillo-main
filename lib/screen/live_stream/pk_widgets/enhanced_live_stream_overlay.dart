import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/smart_pk_controller.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/tiktok_style_pk_widget.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/live_stream_bottom_menu.dart';

/// Enhanced live stream overlay with TikTok-style PK features
/// This widget provides a modern UI overlay for live streaming with smart PK invitations
/// Cleaned up - removed confusing elements
class EnhancedLiveStreamOverlay extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPKPressed;
  final bool showPKFeatures;
  
  const EnhancedLiveStreamOverlay({
    Key? key,
    required this.child,
    this.onPKPressed,
    this.showPKFeatures = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Main live stream content
        child,
        
        // TikTok-style PK overlay (only show if enabled)
        if (showPKFeatures)
          TikTokStylePKWidget(
            onPKButtonPressed: onPKPressed,
          ),
          
        // Enhanced bottom menu with co-hosting and PK invitations
        if (showPKFeatures)
          LiveStreamBottomMenu(
            isHost: showPKFeatures,
            onCoHostPressed: () {
              // Handle co-host button press
            },
            onPKPressed: onPKPressed,
          ),
      ],
    );
  }
}

/// Smart PK initialization widget
/// Use this to initialize the SmartPKController when starting a live stream
class SmartPKInitializer extends StatelessWidget {
  final Widget child;
  
  const SmartPKInitializer({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize SmartPKController
    Get.put(SmartPKController(), permanent: true);
    
    return child;
  }
}

/// PK Status indicator widget for showing current PK battle state
class PKStatusIndicator extends StatelessWidget {
  final bool isInPKBattle;
  final String? opponentName;
  final int? timeRemaining; // seconds
  
  const PKStatusIndicator({
    Key? key,
    required this.isInPKBattle,
    this.opponentName,
    this.timeRemaining,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isInPKBattle) {
      return const SizedBox.shrink();
    }
    
    return Positioned(
      top: 100,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF3366), Color(0xFFFF6B9D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF3366).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // PK Battle indicator
            Row(
              children: [
                const Icon(
                  Icons.flash_on_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'PK BATTLE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            // Opponent info
            if (opponentName != null)
              Expanded(
                child: Text(
                  'vs $opponentName',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            
            // Timer
            if (timeRemaining != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatTime(timeRemaining!),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

/// Quick actions floating button for PK features
class PKQuickActions extends StatelessWidget {
  final VoidCallback? onSendGift;
  final VoidCallback? onInviteFriends;
  final VoidCallback? onEndPK;
  final bool isInPK;
  
  const PKQuickActions({
    Key? key,
    this.onSendGift,
    this.onInviteFriends,
    this.onEndPK,
    this.isInPK = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 16,
      bottom: 120,
      child: Column(
        children: [
          // Send Gift button
          if (isInPK)
            _buildActionButton(
              icon: Icons.card_giftcard,
              color: const Color(0xFFFFD700),
              onTap: onSendGift,
            ),
          
          if (isInPK) const SizedBox(height: 12),
          
          // Invite Friends button
          _buildActionButton(
            icon: Icons.person_add,
            color: const Color(0xFF00FF88),
            onTap: onInviteFriends,
          ),
          
          const SizedBox(height: 12),
          
          // End PK button (only when in PK)
          if (isInPK)
            _buildActionButton(
              icon: Icons.stop,
              color: const Color(0xFFFF3366),
              onTap: onEndPK,
            ),
        ],
      ),
    );
  }
  
  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Center(
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

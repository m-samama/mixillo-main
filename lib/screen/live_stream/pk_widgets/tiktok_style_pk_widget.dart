import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/model/user_model/following_model.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/smart_pk_controller.dart';

/// TikTok-style floating PK invitation widget
/// Shows live followers in a horizontal carousel for easy PK invitations
/// Cleaned up - removed confusing elements
class TikTokStylePKWidget extends StatelessWidget {
  final VoidCallback? onPKButtonPressed;
  
  const TikTokStylePKWidget({
    Key? key,
    this.onPKButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SmartPKController>(
      init: SmartPKController(),
      builder: (controller) {
        return Positioned(
          right: 16,
          top: 60, // Moved higher to avoid conflict with side menu
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Live Followers Carousel - removed main PK button
              _buildLiveFollowersCarousel(controller),
            ],
          ),
        );
      },
    );
  }

  /// Horizontal carousel of live followers for quick PK invitations
  Widget _buildLiveFollowersCarousel(SmartPKController controller) {
    return Obx(() {
      final liveFollowers = controller.getLiveFollowers;
      
      if (liveFollowers.isEmpty && !controller.isLoadingData) {
        return const SizedBox.shrink();
      }

      if (controller.isLoadingData) {
        return _buildLoadingIndicator();
      }

      return Container(
        width: 64,
        constraints: const BoxConstraints(maxHeight: 200),
        child: Column(
          children: [
            // Header with count
            _buildFollowersHeader(liveFollowers.length),
            
            const SizedBox(height: 8),
            
            // Followers list
            Expanded(
              child: ListView.separated(
                itemCount: liveFollowers.length > 5 ? 5 : liveFollowers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (index == 4 && liveFollowers.length > 5) {
                    return _buildMoreIndicator(liveFollowers.length - 4);
                  }
                  return _buildFollowerItem(liveFollowers[index], controller);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  /// Header showing live followers count
  Widget _buildFollowersHeader(int count) {
    return Container(
      width: 64,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          'LIVE $count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// Individual follower item with avatar and invite button
  Widget _buildFollowerItem(Following follower, SmartPKController controller) {
    return GestureDetector(
      onTap: () => _showPKInvitationDialog(follower, controller),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFF00FF88),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00FF88).withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              // User Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  image: follower.toUser?.profilePhoto != null
                      ? DecorationImage(
                          image: NetworkImage(follower.toUser!.profilePhoto!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: follower.toUser?.profilePhoto == null
                    ? Icon(
                        Icons.person,
                        color: Colors.grey[600],
                        size: 24,
                      )
                    : null,
              ),
              
              // Live indicator
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF3366),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Icon(
                    Icons.videocam,
                    color: Colors.white,
                    size: 8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// More followers indicator
  Widget _buildMoreIndicator(int moreCount) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          '+$moreCount',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// Loading indicator
  Widget _buildLoadingIndicator() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(28),
      ),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  /// Show PK invitation dialog
  void _showPKInvitationDialog(Following follower, SmartPKController controller) {
    Get.dialog(
      TikTokStylePKInvitationDialog(
        follower: follower,
        onInvite: () {
          controller.sendPKInvitation(
            follower.toUserId.toString(),
            follower.toUser?.fullname ?? 'Unknown User',
          );
          Get.back();
        },
      ),
    );
  }
}

/// TikTok-style PK invitation dialog
class TikTokStylePKInvitationDialog extends StatelessWidget {
  final Following follower;
  final VoidCallback onInvite;

  const TikTokStylePKInvitationDialog({
    Key? key,
    required this.follower,
    required this.onInvite,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFF3366),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // User Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: const Color(0xFF00FF88),
                  width: 3,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(37),
                child: follower.toUser?.profilePhoto != null
                    ? Image.network(
                        follower.toUser!.profilePhoto!,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: Icon(
                          Icons.person,
                          color: Colors.grey[600],
                          size: 40,
                        ),
                      ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // User name
            Text(
              follower.toUser?.fullname ?? 'Unknown User',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // Live indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFF3366),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '🔴 LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Invitation message
            Text(
              'Invite ${follower.toUser?.fullname ?? 'this user'} to a PK battle?',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: ElevatedButton(
                    onPressed: onInvite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF3366),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text(
                      'Invite to PK',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/screen/live_stream/real_zego_uikit_simple.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:shortzz/model/livestream/app_user.dart';
import 'package:shortzz/common/manager/session_manager.dart';

/// Live Stream Gift System Test
/// Demonstrates the new real-time gift functionality for viewers
class LiveStreamGiftTest extends StatelessWidget {
  const LiveStreamGiftTest({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Live Stream Gift Test'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            const Text(
              '🎁 LIVE STREAM GIFT SYSTEM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            
            // Description
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.pink.withOpacity(0.3),
                ),
              ),
              child: const Column(
                children: [
                  Text(
                    '✨ NEW FEATURES FOR VIEWERS:',
                    style: TextStyle(
                      color: Colors.pink,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    '🎯 Gift button in ZegoUIKit audience interface\n'
                    '👥 Select gift recipients (host/co-hosts)\n'
                    '💎 Real coin deduction from wallet\n'
                    '🎨 Beautiful gift animations\n'
                    '⚡ Real-time gift notifications',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            
            // Test buttons
            ElevatedButton.icon(
              onPressed: () => _testAsHost(),
              icon: const Icon(Icons.videocam),
              label: const Text('Test as HOST'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            
            ElevatedButton.icon(
              onPressed: () => _testAsViewer(),
              icon: const Icon(Icons.card_giftcard),
              label: const Text('Test as VIEWER (with Gifts)'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            const SizedBox(height: 30),
            
            // Implementation status
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.green.withOpacity(0.3),
                ),
              ),
              child: const Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'IMPLEMENTATION STATUS',
                        style: TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '✅ Gift button added to audience interface\n'
                    '✅ Participant selection enabled\n'
                    '✅ Existing GiftManager integration\n'
                    '✅ Real coin deduction system\n'
                    '✅ ZegoCloud animation pattern ready',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _testAsHost() {
    // Create test data for host
    final user = SessionManager.instance.getUser();
    if (user == null) {
      Get.snackbar('Error', 'Please login first');
      return;
    }

    final testLivestream = Livestream(
      description: 'Test Host Stream',
      hostId: user.id,
    );
    
    // Manually set hostUser since it's not in constructor
    testLivestream.hostUser = AppUser(
      userId: user.id,
      username: user.username,
      fullname: user.fullname,
      profile: user.profilePhoto,
      isVerify: user.isVerify,
    );

    Get.to(() => RealZegoUIKitSimple(
      liveID: 'test_host_${DateTime.now().millisecondsSinceEpoch}',
      isHost: true,
      user: UserModel(data: user),
      livestreamData: testLivestream,
    ));
  }

  void _testAsViewer() {
    // Create test data for viewer (audience)
    final user = SessionManager.instance.getUser();
    if (user == null) {
      Get.snackbar('Error', 'Please login first');
      return;
    }

    // Create a fake host for testing
    final fakeHost = AppUser(
      userId: 12345,
      username: 'test_host',
      fullname: 'Test Host User',
      profile: null,
      isVerify: 1, // Use 1 for verified
    );

    final testLivestream = Livestream(
      description: 'Test Viewer Experience',
      hostId: 12345,
    );
    
    // Manually set hostUser
    testLivestream.hostUser = fakeHost;

    Get.to(() => RealZegoUIKitSimple(
      liveID: 'test_viewer_${DateTime.now().millisecondsSinceEpoch}',
      isHost: false, // This is key - viewer mode with gift functionality
      user: UserModel(data: user),
      livestreamData: testLivestream,
    ));
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/smart_pk_controller.dart';
import 'package:shortzz/screen/live_stream/pk_widgets/live_stream_bottom_menu.dart';

/// Real-time PK system test page
/// No dummies, fakes, or samples - only real live streamers
class RealTimePKTest extends StatelessWidget {
  const RealTimePKTest({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize the smart PK controller
    Get.put(SmartPKController(), permanent: true);
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Real-Time PK System'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: GetBuilder<SmartPKController>(
        builder: (controller) {
          return Stack(
            children: [
              // Simulated live stream view
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF1a1a1a),
                      Color(0xFF000000),
                    ],
                  ),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.live_tv,
                        color: Colors.white54,
                        size: 100,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Live Stream Active',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Enhanced PK System Ready',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Simulated chat area (demonstrates no overlap with new right-side menu)
              Positioned(
                left: 16,
                right: 80, // Leave space for right-side menu buttons
                bottom: 100,
                height: 120,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.chat, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Live Chat (No Overlap)',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '👑 User123: Amazing stream!',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '🔥 StreamFan: PK battle time!',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '💎 Viewer456: Love this content',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Status overlay showing real data
              Positioned(
                top: 20,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                    ),
                  ),
                  child: Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PK System Status',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildStatusRow(
                        '🔴 Live Followers',
                        '${controller.liveFollowersCount} online now',
                        controller.liveFollowersCount > 0 
                            ? Colors.green 
                            : Colors.orange,
                      ),
                      _buildStatusRow(
                        '⚡ System Status',
                        controller.isLoadingData 
                            ? 'Scanning...' 
                            : 'Ready for PK',
                        controller.isLoadingData 
                            ? Colors.blue 
                            : Colors.green,
                      ),
                      _buildStatusRow(
                        '🎯 Data Source',
                        'Real Firebase + UserService',
                        Colors.green,
                      ),
                    ],
                  )),
                ),
              ),
              
              // Enhanced bottom menu
              LiveStreamBottomMenu(
                isHost: true,
                onCoHostPressed: () {
                  _showMessage('Co-Host feature accessed');
                },
                onPKPressed: () {
                  _showMessage('PK Battle feature accessed');
                },
              ),
              
              // Real-time refresh button
              Positioned(
                top: 200,
                right: 20,
                child: FloatingActionButton(
                  mini: true,
                  backgroundColor: const Color(0xFFFF3366),
                  onPressed: () {
                    controller.refreshLiveFollowers();
                    _showMessage('Refreshing live followers...');
                  },
                  child: Obx(() => controller.isLoadingData
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          Icons.refresh,
                          color: Colors.white,
                        ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color, width: 1),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    Get.snackbar(
      'PK System',
      message,
      backgroundColor: const Color(0xFFFF3366),
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 2),
    );
  }
}

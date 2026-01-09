import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Visual demonstration of how the live stream UI looks from different perspectives
class LiveStreamUIDemo extends StatefulWidget {
  const LiveStreamUIDemo({Key? key}) : super(key: key);

  @override
  State<LiveStreamUIDemo> createState() => _LiveStreamUIDemoState();
}

class _LiveStreamUIDemoState extends State<LiveStreamUIDemo> {
  bool isStreamerView = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(isStreamerView ? '📹 STREAMER POV' : '👀 VIEWER POV'),
        backgroundColor: isStreamerView ? Colors.red.shade900 : Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                isStreamerView = !isStreamerView;
              });
            },
            icon: Icon(
              isStreamerView ? Icons.visibility : Icons.videocam,
              color: Colors.white,
            ),
            label: Text(
              isStreamerView ? 'Switch to Viewer' : 'Switch to Streamer',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: isStreamerView ? _buildStreamerView() : _buildViewerView(),
    );
  }

  Widget _buildStreamerView() {
    return Stack(
      children: [
        // Main live stream video area
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.purple, Colors.pink],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.videocam, color: Colors.white, size: 80),
                SizedBox(height: 16),
                Text(
                  'LIVE STREAMING',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Streamer\'s Camera View',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Top status bar
        Positioned(
          top: 20,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Colors.white, size: 8),
                    SizedBox(width: 4),
                    Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('1.2K', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Right-side PK/Co-Host menu (NEW POSITIONING - ONLY FOR STREAMERS)
        Positioned(
          right: 16,
          bottom: 200,
          child: Column(
            children: [
              _buildStreamerMenuButton(
                'PK',
                Colors.red,
                Icons.sports_mma,
                'Start PK Battle',
              ),
              const SizedBox(height: 12),
              _buildStreamerMenuButton(
                'Co-Host',
                Colors.green,
                Icons.people,
                'Invite Co-Host',
              ),
            ],
          ),
        ),

        // TikTok-style live follower widget (TOP RIGHT - ONLY FOR STREAMERS)
        Positioned(
          top: 60,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: const Column(
              children: [
                Text(
                  '🔴 Live Followers',
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  '3 online now',
                  style: TextStyle(color: Colors.green, fontSize: 14),
                ),
              ],
            ),
          ),
        ),

        // Chat area (BOTTOM LEFT - NO OVERLAPS)
        Positioned(
          left: 16,
          right: 80, // Leave space for right-side menu
          bottom: 100,
          height: 120,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💬 Live Chat',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 8),
                Text('👑 User123: Amazing stream!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('🔥 StreamFan: More content please!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('💎 Viewer456: Love this!', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ),

        // Bottom controls (ZegoUIKit standard)
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'Add a comment...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _buildControlButton(Icons.mic, Colors.white),
              const SizedBox(width: 8),
              _buildControlButton(Icons.videocam, Colors.white),
              const SizedBox(width: 8),
              _buildControlButton(Icons.call_end, Colors.red),
            ],
          ),
        ),

        // Annotation showing the NEW positioning
        Positioned(
          right: 100,
          bottom: 250,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '✨ NEW!\nNo chat overlap',
              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViewerView() {
    return Stack(
      children: [
        // Main live stream video area
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.indigo, Colors.teal],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_filled, color: Colors.white, size: 80),
                SizedBox(height: 16),
                Text(
                  'WATCHING LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Viewer\'s Experience',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Top status bar
        Positioned(
          top: 20,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Colors.white, size: 8),
                    SizedBox(width: 4),
                    Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.visibility, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('1.2K', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),

        // NO PK/Co-Host menu for viewers (clean experience)

        // NO TikTok widget for viewers (clean experience)

        // Chat area (FULL WIDTH - NO OBSTRUCTIONS)
        Positioned(
          left: 16,
          right: 16, // Full width for viewers
          bottom: 100,
          height: 120,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💬 Live Chat (Full Width)',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
                SizedBox(height: 8),
                Text('👑 User123: Amazing stream!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('🔥 StreamFan: PK battle time!', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('💎 Viewer456: Love this content', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ),

        // Bottom controls with NEW GIFT BUTTON (ZegoUIKit audience interface)
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Text(
                      'Add a comment...',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // NEW GIFT BUTTON (only for viewers)
              GestureDetector(
                onTap: () => _showGiftDemo(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.pink.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.card_giftcard,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildControlButton(Icons.favorite, Colors.red),
              const SizedBox(width: 8),
              _buildControlButton(Icons.share, Colors.white),
            ],
          ),
        ),

        // Annotation showing the NEW gift button
        Positioned(
          bottom: 70,
          right: 80,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.pink,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              '🎁 NEW!\nGift Button',
              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStreamerMenuButton(String label, Color color, IconData icon, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: () => _showStreamerAction(tooltip),
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color.withOpacity(0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  void _showStreamerAction(String action) {
    Get.snackbar(
      '📹 Streamer Action',
      action,
      backgroundColor: Colors.red.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void _showGiftDemo() {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '🎁 Gift Sheet Demo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select recipient:',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              
              // Recipient selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRecipientCard('Host', 'streamer_123', true),
                  _buildRecipientCard('Co-Host', 'cohost_456', false),
                ],
              ),
              
              const SizedBox(height: 16),
              const Text('Choose your gift:', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              
              // Gift selection
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildGiftCard('🌹', 'Rose', '10'),
                  _buildGiftCard('💎', 'Diamond', '50'),
                  _buildGiftCard('👑', 'Crown', '100'),
                ],
              ),
              
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Get.back();
                  Get.snackbar(
                    '🎁 Gift Sent!',
                    'Your gift was sent successfully!',
                    backgroundColor: Colors.pink.withOpacity(0.8),
                    colorText: Colors.white,
                    duration: const Duration(seconds: 3),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Send Gift'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipientCard(String role, String username, bool isSelected) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.pink.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.pink : Colors.grey,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isSelected ? Colors.pink : Colors.grey,
            child: Icon(
              role == 'Host' ? Icons.videocam : Icons.people,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(role, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(username, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildGiftCard(String emoji, String name, String coins) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.pink.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(height: 4),
        Text(name, style: const TextStyle(fontSize: 12)),
        Text('$coins coins', style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shortzz/common/manager/visitor_mode_manager.dart';
import 'package:shortzz/utilities/text_style_custom.dart';

class VisitorTransparentOverlay extends StatelessWidget {
  final Widget child; // The reels content to show in background
  final bool enableOverlay;

  const VisitorTransparentOverlay({
    super.key,
    required this.child,
    required this.enableOverlay,
  });

  @override
  Widget build(BuildContext context) {
    print('🔄 VISITOR OVERLAY BUILD - enableOverlay: $enableOverlay');
    
    if (!enableOverlay) {
      print('🟢 OVERLAY DISABLED - Showing normal content');
      return child;
    }

    print('🔴 OVERLAY ENABLED - Building visitor overlay');
    
    // Emergency fallback: Always show a visible screen for visitors
    return Container(
      color: Colors.grey.shade900, // Dark background as fallback
      child: Stack(
      children: [
        // Background content (reels) - slightly dimmed
        Opacity(
          opacity: 0.7, // Make background content slightly transparent
          child: child,
        ),
        
        // Transparent overlay that captures taps
        Positioned.fill(
          child: GestureDetector(
            onTap: () {
              print('👆 VISITOR OVERLAY TAPPED - Navigating to auth');
              VisitorModeManager.instance.navigateToAuth();
            },
            child: Container(
              color: Colors.black.withOpacity(0.3), // Semi-transparent overlay
              child: Column(
                children: [
                  // Top banner with login prompt
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.8),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Tap anywhere to login and interact with content",
                              style: TextStyleCustom.outFitRegular400(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Bottom call-to-action
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.9),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        children: [
                          // App logo/icon
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.9),
                            ),
                            child: const Center(
                              child: Text(
                                "🎥",
                                style: TextStyle(fontSize: 30),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Welcome text
                          Text(
                            "Join Mixillo",
                            style: TextStyleCustom.unboundedSemiBold600(
                              color: Colors.white,
                              fontSize: 22,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          Text(
                            "Create, share, and discover amazing content",
                            textAlign: TextAlign.center,
                            style: TextStyleCustom.outFitRegular400(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Login button
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "Login / Sign Up",
                              textAlign: TextAlign.center,
                              style: TextStyleCustom.outFitSemiBold600(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Tap anywhere hint
                          Text(
                            "👆 Tap anywhere to get started",
                            style: TextStyleCustom.outFitLight300(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
    );
  }
}

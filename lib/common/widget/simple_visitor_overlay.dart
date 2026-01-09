import 'package:flutter/material.dart';
import 'package:shortzz/common/manager/visitor_mode_manager.dart';

class SimpleVisitorOverlay extends StatelessWidget {
  final Widget child; // The reels content to show in background
  final bool enableOverlay;

  const SimpleVisitorOverlay({
    super.key,
    required this.child,
    required this.enableOverlay,
  });

  @override
  Widget build(BuildContext context) {
    print('🔄 SIMPLE VISITOR OVERLAY - enableOverlay: $enableOverlay');
    
    if (!enableOverlay) {
      print('🟢 OVERLAY DISABLED - Showing normal content');
      return child;
    }

    print('🔴 OVERLAY ENABLED - Showing visitor welcome screen');
    
    // For visitors, show a simple welcome screen instead of complex overlay
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.purple.shade900,
                Colors.black,
                Colors.blue.shade900,
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    "🎬",
                    style: TextStyle(fontSize: 60),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              
              // Welcome text
              const Text(
                "Welcome to Mixillo",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Subtitle
              const Text(
                "Discover Amazing Content",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 60),
              
              // Login button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      print('👆 VISITOR LOGIN BUTTON TAPPED');
                      VisitorModeManager.instance.navigateToAuth();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: const Text(
                      "Login / Sign Up",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Browse as guest button
              TextButton(
                onPressed: () {
                  print('👆 BROWSE AS GUEST TAPPED');
                  // Show a message for now
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to access all features'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                },
                child: const Text(
                  "Browse as Guest",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Features
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Join to create, share & discover videos",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

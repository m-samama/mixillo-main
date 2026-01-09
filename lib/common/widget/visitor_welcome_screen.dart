import 'package:flutter/material.dart';
import 'package:shortzz/common/manager/visitor_mode_manager.dart';
import 'package:shortzz/utilities/text_style_custom.dart';

class VisitorWelcomeScreen extends StatelessWidget {
  const VisitorWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App logo
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Colors.purple.shade700,
                      Colors.blue.shade600,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purple.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    "🎥",
                    style: TextStyle(fontSize: 50),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              
              // Welcome text
              Text(
                "Welcome to Mixillo",
                style: TextStyleCustom.unboundedSemiBold600(
                  color: Colors.white,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 16),
              
              // Subtitle
              Text(
                "Create, Share & Discover",
                style: TextStyleCustom.outFitMedium500(
                  color: Colors.white70,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 8),
              
              // Description
              Text(
                "Join millions of creators sharing amazing content",
                textAlign: TextAlign.center,
                style: TextStyleCustom.outFitRegular400(
                  color: Colors.white60,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 60),
              
              // Features list
              _buildFeature("📱", "Watch unlimited videos"),
              const SizedBox(height: 16),
              _buildFeature("🎬", "Create your own content"),
              const SizedBox(height: 16),
              _buildFeature("👥", "Connect with creators"),
              const SizedBox(height: 16),
              _buildFeature("🚀", "Discover trending content"),
              
              const SizedBox(height: 60),
              
              // Login button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    VisitorModeManager.instance.navigateToAuth();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: Text(
                    "Get Started",
                    style: TextStyleCustom.outFitSemiBold600(
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Secondary button
              TextButton(
                onPressed: () {
                  VisitorModeManager.instance.navigateToAuth();
                },
                child: Text(
                  "Already have an account? Login",
                  style: TextStyleCustom.outFitRegular400(
                    color: Colors.white70,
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
  
  Widget _buildFeature(String emoji, String text) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyleCustom.outFitRegular400(
              color: Colors.white,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}

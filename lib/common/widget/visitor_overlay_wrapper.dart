import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/visitor_overlay_controller.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/screen/auth_screen/auth_screen_controller.dart';
import 'package:shortzz/screen/auth_screen/login_screen.dart';
import 'package:shortzz/screen/auth_screen/registration_screen.dart';
import 'package:shortzz/utilities/text_style_custom.dart';

class VisitorOverlayWrapper extends StatelessWidget {
  final Widget child;
  final bool enableOverlay;

  const VisitorOverlayWrapper({
    super.key,
    required this.child,
    this.enableOverlay = true,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VisitorOverlayController());
    
    return Stack(
      children: [
        // Original content (video reels)
        child,
        
        // Overlay for non-logged users
        if (enableOverlay)
          Obx(() {
            if (!controller.isOverlayVisible.value || SessionManager.instance.isLogin()) {
              return const SizedBox.shrink();
            }
            return GestureDetector(
              // Block all interactions by absorbing gestures
              onTap: () {}, // Absorb tap
              onPanDown: (_) {}, // Absorb pan
              onLongPress: () {}, // Absorb long press
              child: Container(
                // Full screen overlay that blocks interactions
                width: double.infinity,
                height: double.infinity,
                color: Colors.transparent,
                child: const VisitorAuthOverlay(),
              ),
            );
          }),
      ],
    );
  }
}

class VisitorAuthOverlay extends StatefulWidget {
  const VisitorAuthOverlay({super.key});

  @override
  State<VisitorAuthOverlay> createState() => _VisitorAuthOverlayState();
}

class _VisitorAuthOverlayState extends State<VisitorAuthOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    // Start animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    final controller = Get.find<VisitorOverlayController>();
    // Pre-initialize the AuthScreenController to prevent "not found" error
    Get.put(AuthScreenController(), permanent: true);
    
    Get.to(() => const LoginScreen())?.then((result) {
      // Check if user logged in successfully
      if (SessionManager.instance.isLogin()) {
        controller.onAuthSuccess();
      }
    });
  }

  void _navigateToRegister() {
    final controller = Get.find<VisitorOverlayController>();
    // Pre-initialize the AuthScreenController to prevent "not found" error
    Get.put(AuthScreenController(), permanent: true);
    
    Get.to(() => const RegistrationScreen())?.then((result) {
      // Check if user registered successfully
      if (SessionManager.instance.isLogin()) {
        controller.onAuthSuccess();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          // Transparent background to show video reels behind
          color: Colors.transparent,
          child: SafeArea(
            child: Column(
              children: [
                // Spacer to push content to bottom
                const Expanded(flex: 3, child: SizedBox()),
                
                // Main overlay content with enhanced visibility over video
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF0eb0e7).withValues(alpha: 0.98), // More opaque for better readability
                            const Color(0xFF1255b4).withValues(alpha: 0.98),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4), // Enhanced shadow for better contrast
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          ),
                          // Additional inner glow for better visibility over video
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.1),
                            blurRadius: 5,
                            offset: const Offset(0, -2),
                          ),
                        ],
                        // Adding border for better definition against video background
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // App Logo/Icon
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_circle_fill,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          
                          const SizedBox(height: 24),
                          
                          // Title
                          Text(
                            'Join the Fun!',
                            style: TextStyleCustom.outFitBold700(
                              fontSize: 28,
                              color: Colors.white,
                            ).copyWith(
                              decoration: TextDecoration.none,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          
                          const SizedBox(height: 12),
                          
                          // Description
                          Text(
                            'Create an account or sign in to like, comment, and share amazing videos!',
                            style: TextStyleCustom.outFitRegular400(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ).copyWith(
                              decoration: TextDecoration.none,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          
                          const SizedBox(height: 32),
                          
                          // Sign Up Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _navigateToRegister,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF1255b4),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                'Sign Up',
                                style: TextStyleCustom.outFitSemiBold600(
                                  fontSize: 18,
                                  color: const Color(0xFF1255b4),
                                ).copyWith(
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: _navigateToLogin,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: Colors.white,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Text(
                                'Log In',
                                style: TextStyleCustom.outFitSemiBold600(
                                  fontSize: 18,
                                  color: Colors.white,
                                ).copyWith(
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }
}

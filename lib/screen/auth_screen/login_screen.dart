import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/widget/privacy_policy_text.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/screen/auth_screen/auth_screen_controller.dart';
import 'package:shortzz/screen/auth_screen/forget_password_sheet.dart';
import 'package:shortzz/screen/auth_screen/registration_screen.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';

import '../../common/widget/gradient_text.dart';
import '../../utilities/style_res.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller with error handling
    AuthScreenController controller;
    try {
      controller = Get.find<AuthScreenController>();
    } catch (e) {
      controller = Get.put(AuthScreenController(), permanent: true);
    }
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        height: Get.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0eb0e7),
              Color(0xFF1255b4),
              Color(0xFF0B1426),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Background pattern overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.3),
                    ],
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    // Modern welcome section
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Welcome text with modern typography
                          Container(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              LKey.signIn.tr.toUpperCase(),
                              style: TextStyleCustom.unboundedBlack900(
                                fontSize: 32,
                                color: Colors.white,
                              ).copyWith(
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w900,
                                shadows: [
                                  Shadow(
                                    blurRadius: 10,
                                    color: Colors.black.withValues(alpha: 0.3),
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          GradientText(
                            LKey.toContinue.tr.toUpperCase(),
                            gradient: LinearGradient(
                              colors: [
                                Colors.white,
                                Colors.white.withValues(alpha: 0.8),
                              ],
                            ),
                            style: TextStyleCustom.unboundedBlack900(
                              fontSize: 20,
                              color: Colors.white,
                            ).copyWith(
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 50),
                          
                          // Modern login form card
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, -5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                _ModernTextField(
                                  controller: controller.emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  title: LKey.enterYourEmail.tr,
                                  icon: Icons.email_outlined,
                                ),
                                const SizedBox(height: 20),
                                _ModernTextField(
                                  isPasswordField: true,
                                  title: LKey.enterPassword.tr,
                                  controller: controller.passwordController,
                                  icon: Icons.lock_outline,
                                ),
                                const SizedBox(height: 16),
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: InkWell(
                                    onTap: () {
                                      Get.bottomSheet(const ForgetPasswordSheet(), isScrollControlled: true)
                                          .then((value) => controller.forgetEmailController.clear());
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                      child: Text(
                                        LKey.forgetPassword.tr,
                                        style: TextStyleCustom.outFitRegular400(
                                          fontSize: 14,
                                          color: const Color(0xFF1255b4),
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                          decorationColor: const Color(0xFF1255b4),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 30),
                                // Modern login button
                                Container(
                                  width: double.infinity,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient: StyleRes.themeGradient,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF1255b4).withValues(alpha: 0.3),
                                        blurRadius: 12,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: controller.onLogin,
                                      borderRadius: BorderRadius.circular(16),
                                      child: Center(
                                        child: Text(
                                          LKey.logIn.tr,
                                          style: TextStyleCustom.outFitRegular400(
                                            fontSize: 18,
                                            color: Colors.white,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Create account section
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      child: InkWell(
                        onTap: () {
                          controller.fullNameController.clear();
                          controller.emailController.clear();
                          controller.passwordController.clear();
                          controller.confirmPassController.clear();
                          Get.to(() => const RegistrationScreen());
                        },
                        child: Container(
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              LKey.createAccountHere.tr,
                              style: TextStyleCustom.outFitRegular400(
                                color: Colors.white,
                                fontSize: 16,
                              ).copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Social login section
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withValues(alpha: 0.5),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Text(
                                  LKey.continueWith.tr,
                                  style: TextStyleCustom.outFitRegular400(
                                    fontSize: 14,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ).copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 1,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withValues(alpha: 0.5),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (Platform.isIOS)
                                _ModernSocialBtn(
                                  onTap: controller.onAppleTap,
                                  icon: AssetRes.icApple,
                                ),
                              if (Platform.isIOS) const SizedBox(width: 16),
                              _ModernSocialBtn(
                                onTap: controller.onGoogleTap,
                                icon: AssetRes.icGoogle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                          const PrivacyPolicyText()
                        ],
                      ),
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
}

// Modern text field component
class _ModernTextField extends StatefulWidget {
  final bool isPasswordField;
  final String title;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final IconData icon;

  const _ModernTextField({
    this.isPasswordField = false,
    required this.title,
    required this.controller,
    this.keyboardType,
    required this.icon,
  });

  @override
  State<_ModernTextField> createState() => _ModernTextFieldState();
}

class _ModernTextFieldState extends State<_ModernTextField> {
  bool isHide = true;
  bool isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: TextStyleCustom.outFitRegular400(
            fontSize: 14,
            color: const Color(0xFF454545),
          ).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isFocused 
                ? const Color(0xFF1255b4) 
                : const Color(0xFFE0E0E0),
              width: isFocused ? 2 : 1,
            ),
          ),
          child: Focus(
            onFocusChange: (focused) {
              setState(() {
                isFocused = focused;
              });
            },
            child: TextField(
              controller: widget.controller,
              style: TextStyleCustom.outFitRegular400(
                color: const Color(0xFF2D3748),
                fontSize: 16,
              ),
              onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
              obscureText: widget.isPasswordField && isHide,
              keyboardType: widget.keyboardType ?? TextInputType.text,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Enter here..',
                hintStyle: TextStyleCustom.outFitRegular400(
                  color: const Color(0xFF9CA3AF),
                  fontSize: 16,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.only(left: 4, right: 8),
                  child: Icon(
                    widget.icon,
                    color: isFocused 
                      ? const Color(0xFF1255b4) 
                      : const Color(0xFF9CA3AF),
                    size: 20,
                  ),
                ),
                suffixIcon: widget.isPasswordField
                    ? InkWell(
                        onTap: () {
                          setState(() {
                            isHide = !isHide;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: Icon(
                            isHide ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF9CA3AF),
                            size: 20,
                          ),
                        ),
                      )
                    : null,
              ),
              cursorColor: const Color(0xFF1255b4),
            ),
          ),
        ),
      ],
    );
  }
}

// Modern social button
class _ModernSocialBtn extends StatelessWidget {
  final String icon;
  final VoidCallback onTap;

  const _ModernSocialBtn({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        width: 56,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Image.asset(
            icon,
            height: 24,
            width: 24,
          ),
        ),
      ),
    );
  }
}

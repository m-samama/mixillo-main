import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/widget/gradient_text.dart';
import 'package:shortzz/common/widget/privacy_policy_text.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/screen/auth_screen/auth_screen_controller.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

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
      body: Container(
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
        child: SafeArea(
          child: Column(
            children: [
              // Custom back button
              Container(
                padding: const EdgeInsets.only(left: 10, top: 10),
                child: Row(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Main content
              Expanded(
                child: SingleChildScrollView(
                  dragStartBehavior: DragStartBehavior.down,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        
                        // Header section
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LKey.signUp.tr.toUpperCase(),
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
                            const SizedBox(height: 4),
                            GradientText(
                              '& ${LKey.startJourney.tr.toUpperCase()}',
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
                          ],
                        ),
                        
                        const SizedBox(height: 40),
                        
                        // Registration form card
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
                                controller: controller.fullNameController,
                                title: LKey.fullName.tr,
                                icon: Icons.person_outline,
                              ),
                              const SizedBox(height: 20),
                              _ModernTextField(
                                controller: controller.emailController,
                                title: LKey.email.tr,
                                keyboardType: TextInputType.emailAddress,
                                icon: Icons.email_outlined,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _ModernTextField(
                                      controller: controller.phoneNumberController,
                                      title: LKey.phoneNumber.tr,
                                      icon: Icons.phone_outlined,
                                      keyboardType: TextInputType.phone,
                                      prefixText: 'US +1',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Container(
                                    margin: const EdgeInsets.only(top: 22),
                                    child: _ModernButton(
                                      onTap: controller.sendOTP,
                                      title: LKey.sendOtp.tr,
                                      isSecondary: true,
                                      width: 100,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _ModernTextField(
                                controller: controller.otpController,
                                title: LKey.otp.tr,
                                keyboardType: TextInputType.number,
                                icon: Icons.security_outlined,
                              ),
                              const SizedBox(height: 20),
                              _ModernTextField(
                                controller: controller.passwordController,
                                title: LKey.password.tr,
                                isPasswordField: true,
                                icon: Icons.lock_outline,
                              ),
                              const SizedBox(height: 20),
                              _ModernTextField(
                                controller: controller.confirmPassController,
                                title: LKey.reTypePassword.tr,
                                isPasswordField: true,
                                icon: Icons.lock_outline,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Bottom section
              Container(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: [
                    // Create account button
                    _ModernButton(
                      onTap: controller.onCreateAccount,
                      title: LKey.createAccount.tr,
                      isSecondary: false,
                    ),
                    const SizedBox(height: 20),
                    const PrivacyPolicyText(),
                  ],
                ),
              ),
            ],
          ),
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
  final String? prefixText;

  const _ModernTextField({
    this.isPasswordField = false,
    required this.title,
    required this.controller,
    this.keyboardType,
    required this.icon,
    this.prefixText,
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
            child: Row(
              children: [
                if (widget.prefixText != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      ),
                    ),
                    child: Text(
                      widget.prefixText!,
                      style: TextStyleCustom.outFitRegular400(
                        color: const Color(0xFF454545),
                        fontSize: 16,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                Expanded(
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
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: widget.prefixText != null ? 12 : 16,
                        vertical: 16,
                      ),
                      prefixIcon: widget.prefixText == null ? Container(
                        margin: const EdgeInsets.only(left: 4, right: 8),
                        child: Icon(
                          widget.icon,
                          color: isFocused 
                            ? const Color(0xFF1255b4) 
                            : const Color(0xFF9CA3AF),
                          size: 20,
                        ),
                      ) : null,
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Modern button component
class _ModernButton extends StatelessWidget {
  final VoidCallback onTap;
  final String title;
  final bool isSecondary;
  final double? width;

  const _ModernButton({
    required this.onTap,
    required this.title,
    this.isSecondary = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: isSecondary ? null : StyleRes.themeGradient,
        color: isSecondary ? const Color(0xFFF8F9FA) : null,
        borderRadius: BorderRadius.circular(16),
        border: isSecondary ? Border.all(
          color: const Color(0xFF1255b4),
          width: 1,
        ) : null,
        boxShadow: isSecondary ? null : [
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
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              title,
              style: TextStyleCustom.outFitRegular400(
                fontSize: isSecondary ? 14 : 18,
                color: isSecondary ? const Color(0xFF1255b4) : Colors.white,
              ).copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


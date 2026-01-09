import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/visitor_overlay_controller.dart';
import 'package:shortzz/common/manager/session_manager.dart';

class VisitorActionHandler {
  static VisitorActionHandler instance = VisitorActionHandler();

  /// Check if user can perform the action, if not show overlay
  bool canPerformAction({String? actionMessage}) {
    if (SessionManager.instance.isLogin()) {
      return true;
    }

    // User is not logged in, show overlay and prevent action
    _showAuthPrompt(actionMessage);
    return false;
  }

  void _showAuthPrompt(String? message) {
    if (Get.isRegistered<VisitorOverlayController>()) {
      final controller = Get.find<VisitorOverlayController>();
      controller.showOverlay();
    }
    
    Get.snackbar(
      'Login Required',
      message ?? 'Please login to interact with content',
      duration: const Duration(seconds: 2),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Wrapper for actions that require authentication
  void performAction({
    required VoidCallback action,
    String? authMessage,
  }) {
    if (canPerformAction(actionMessage: authMessage)) {
      action();
    }
  }
}

import 'package:get/get.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/screen/auth_screen/login_screen.dart';

class VisitorModeManager {
  static VisitorModeManager instance = VisitorModeManager();
  
  /// Check if user is in visitor mode (not logged in)
  bool get isVisitorMode {
    final user = SessionManager.instance.getUser();
    return user == null;
  }
  
  /// Check if user is logged in
  bool get isLoggedIn {
    return SessionManager.instance.getUser() != null;
  }
  
  /// Navigate to login/register screen
  void navigateToAuth() {
    Get.off(() => const LoginScreen());
  }
  
  /// Show login prompt dialog
  void showLoginPrompt() {
    Get.snackbar(
      'Login Required',
      'Please log in to interact with content',
      duration: const Duration(seconds: 2),
    );
  }
}

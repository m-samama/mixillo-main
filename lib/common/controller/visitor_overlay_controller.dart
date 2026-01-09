import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/common/manager/session_manager.dart';

class VisitorOverlayController extends BaseController {
  RxBool isOverlayVisible = true.obs;
  RxBool isAuthenticated = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  void checkAuthStatus() {
    isAuthenticated.value = SessionManager.instance.isLogin();
    isOverlayVisible.value = !isAuthenticated.value;
  }

  void hideOverlay() {
    // Only hide overlay if user is authenticated
    if (SessionManager.instance.isLogin()) {
      isOverlayVisible.value = false;
    }
  }

  void showOverlay() {
    if (!SessionManager.instance.isLogin()) {
      isOverlayVisible.value = true;
    }
  }

  void onAuthSuccess() {
    isAuthenticated.value = true;
    isOverlayVisible.value = false;
    showSnackBar('Welcome! You can now interact with videos');
  }
}

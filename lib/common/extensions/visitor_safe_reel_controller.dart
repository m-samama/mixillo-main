import 'package:shortzz/common/manager/visitor_action_handler.dart';
import 'package:shortzz/screen/reels_screen/reel/reel_page_controller.dart';

/// Extension to add visitor-safe actions to ReelController
extension VisitorSafeReelController on ReelController {
  /// Safe like action that checks authentication first
  void safeOnLikeTap() {
    VisitorActionHandler.instance.performAction(
      action: onLikeTap,
      authMessage: 'Login to like this video',
    );
  }

  /// Safe comment action
  void safeOnCommentTap() {
    VisitorActionHandler.instance.performAction(
      action: () => onCommentTap(),
      authMessage: 'Login to comment on this video',
    );
  }

  /// Safe share action
  void safeOnShareTap() {
    VisitorActionHandler.instance.performAction(
      action: onShareTap,
      authMessage: 'Login to share this video',
    );
  }

  /// Safe save action
  void safeOnSaveTap() {
    VisitorActionHandler.instance.performAction(
      action: onSaved,
      authMessage: 'Login to save this video',
    );
  }
}

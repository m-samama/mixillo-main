import 'package:get/get.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/common/manager/logger.dart';

/// Real-time Chat Controller
/// Handles chat messages, moderation, and real-time updates
class ChatController extends GetxController {
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxSet<String> mutedUsers = <String>{}.obs;
  final RxList<UserModel> moderators = <UserModel>[].obs;
  final RxBool isChatEnabled = true.obs;
  
  late UserModel currentUser;
  late bool isHost;

  void initialize(UserModel user, bool isHost) {
    currentUser = user;
    this.isHost = isHost;
  }

  // Send Message
  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    
    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      user: currentUser,
      text: text.trim(),
      timestamp: DateTime.now(),
      isHost: isHost,
      isModerator: moderators.any((mod) => mod.data?.id == currentUser.data?.id),
    );
    
    messages.add(message);
    Loggers.info('💬 Message sent: $text');
  }

  // Moderation
  void muteUser(String userId) {
    mutedUsers.add(userId);
    Get.snackbar('🔇', 'User muted from chat');
  }

  void unmuteUser(String userId) {
    mutedUsers.remove(userId);
    Get.snackbar('🔊', 'User unmuted');
  }

  void deleteMessage(String messageId) {
    messages.removeWhere((msg) => msg.id == messageId);
    Get.snackbar('🗑️', 'Message deleted');
  }

  void addModerator(UserModel user) {
    if (!moderators.any((mod) => mod.data?.id == user.data?.id)) {
      moderators.add(user);
      Get.snackbar('🛡️', '${user.data?.fullname} promoted to moderator');
    }
  }

  void removeModerator(UserModel user) {
    moderators.removeWhere((mod) => mod.data?.id == user.data?.id);
    Get.snackbar('📤', '${user.data?.fullname} removed from moderators');
  }

  bool isUserMuted(String userId) {
    return mutedUsers.contains(userId);
  }

  bool isUserModerator(String userId) {
    return moderators.any((mod) => mod.data?.id == userId);
  }
}

class ChatMessage {
  final String id;
  final UserModel user;
  final String text;
  final DateTime timestamp;
  final bool isHost;
  final bool isModerator;

  ChatMessage({
    required this.id,
    required this.user,
    required this.text,
    required this.timestamp,
    required this.isHost,
    required this.isModerator,
  });
}

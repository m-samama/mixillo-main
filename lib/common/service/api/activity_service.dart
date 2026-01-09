import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/model/activity/user_activity.dart';

class ActivityService {
  static ActivityService instance = ActivityService._();
  ActivityService._();

  /// Fetch user activities (interactions with user's content)
  Future<List<UserActivity>?> fetchUserActivities({
    int? userId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // For now, return mock data since we need backend API endpoints
      // In production, this would call the actual API
      return _getMockActivities();
    } catch (e) {
      Loggers.error('Error fetching user activities: $e');
      return null;
    }
  }

  /// Mark activity as read
  Future<bool> markActivityAsRead(String activityId) async {
    try {
      // Mock implementation - in production this would call API
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      Loggers.error('Error marking activity as read: $e');
      return false;
    }
  }

  /// Mark all activities as read
  Future<bool> markAllActivitiesAsRead() async {
    try {
      // Mock implementation - in production this would call API
      await Future.delayed(const Duration(milliseconds: 500));
      return true;
    } catch (e) {
      Loggers.error('Error marking all activities as read: $e');
      return false;
    }
  }

  /// Get unread activities count
  Future<int> getUnreadActivitiesCount() async {
    try {
      // Mock implementation - in production this would call API
      return 3; // Mock unread count
    } catch (e) {
      Loggers.error('Error fetching unread activities count: $e');
      return 0;
    }
  }

  /// Create activity (when someone interacts with content)
  Future<bool> createActivity({
    required String type,
    required String targetUserId,
    required String targetId,
    required String targetType,
    String? message,
  }) async {
    try {
      // Mock implementation - in production this would call API
      await Future.delayed(const Duration(milliseconds: 200));
      return true;
    } catch (e) {
      Loggers.error('Error creating activity: $e');
      return false;
    }
  }

  /// Mock data for demonstration - remove when backend is ready
  List<UserActivity> _getMockActivities() {
    final now = DateTime.now();
    return [
      UserActivity(
        id: '1',
        type: 'like',
        userId: '123',
        userName: 'John Doe',
        userImage: 'https://via.placeholder.com/100',
        targetId: '456',
        targetType: 'reel',
        targetImage: 'https://via.placeholder.com/150',
        message: 'John Doe liked your reel',
        createdAt: now.subtract(const Duration(minutes: 30)),
        isRead: false,
      ),
      UserActivity(
        id: '2',
        type: 'comment',
        userId: '124',
        userName: 'Jane Smith',
        userImage: 'https://via.placeholder.com/100',
        targetId: '457',
        targetType: 'post',
        targetImage: 'https://via.placeholder.com/150',
        message: 'Jane Smith commented on your post',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      UserActivity(
        id: '3',
        type: 'follow',
        userId: '125',
        userName: 'Mike Johnson',
        userImage: 'https://via.placeholder.com/100',
        targetId: null,
        targetType: 'user',
        targetImage: null,
        message: 'Mike Johnson started following you',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: true,
      ),
      UserActivity(
        id: '4',
        type: 'save',
        userId: '126',
        userName: 'Sarah Wilson',
        userImage: 'https://via.placeholder.com/100',
        targetId: '458',
        targetType: 'reel',
        targetImage: 'https://via.placeholder.com/150',
        message: 'Sarah Wilson saved your reel',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ];
  }
}

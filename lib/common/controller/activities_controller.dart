import 'package:get/get.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/service/api/activity_service.dart';
import 'package:shortzz/model/activity/user_activity.dart';

class ActivitiesController extends GetxController {
  final RxList<UserActivity> activities = <UserActivity>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxInt unreadCount = 0.obs;
  final ActivityService _activityService = ActivityService.instance;

  int _currentPage = 1;
  bool _hasMoreData = true;

  @override
  void onInit() {
    super.onInit();
    fetchActivities();
    fetchUnreadCount();
  }

  /// Fetch activities for the current user
  Future<void> fetchActivities({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 1;
      _hasMoreData = true;
      activities.clear();
    }

    if (!_hasMoreData || isLoading.value) return;

    try {
      isLoading.value = isRefresh || activities.isEmpty;
      isLoadingMore.value = !isRefresh && activities.isNotEmpty;

      final newActivities = await _activityService.fetchUserActivities(
        page: _currentPage,
        limit: 20,
      );

      if (newActivities != null) {
        if (isRefresh) {
          activities.assignAll(newActivities);
        } else {
          activities.addAll(newActivities);
        }

        if (newActivities.length < 20) {
          _hasMoreData = false;
        } else {
          _currentPage++;
        }
      } else {
        _hasMoreData = false;
      }
    } catch (e) {
      Loggers.error('Error fetching activities: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// Load more activities (for pagination)
  Future<void> loadMoreActivities() async {
    if (!_hasMoreData || isLoadingMore.value) return;
    await fetchActivities();
  }

  /// Refresh activities list
  Future<void> refreshActivities() async {
    await fetchActivities(isRefresh: true);
    await fetchUnreadCount();
  }

  /// Mark specific activity as read
  Future<void> markAsRead(UserActivity activity) async {
    if (activity.isRead == true) return;

    try {
      final success = await _activityService.markActivityAsRead(activity.id ?? '');
      if (success) {
        // Update local state
        final index = activities.indexWhere((a) => a.id == activity.id);
        if (index != -1) {
          activities[index] = UserActivity(
            id: activity.id,
            type: activity.type,
            userId: activity.userId,
            userName: activity.userName,
            userImage: activity.userImage,
            targetId: activity.targetId,
            targetType: activity.targetType,
            targetImage: activity.targetImage,
            message: activity.message,
            createdAt: activity.createdAt,
            isRead: true,
          );
          activities.refresh();
          await fetchUnreadCount();
        }
      }
    } catch (e) {
      Loggers.error('Error marking activity as read: $e');
    }
  }

  /// Mark all activities as read
  Future<void> markAllAsRead() async {
    try {
      final success = await _activityService.markAllActivitiesAsRead();
      if (success) {
        // Update local state
        for (int i = 0; i < activities.length; i++) {
          final activity = activities[i];
          activities[i] = UserActivity(
            id: activity.id,
            type: activity.type,
            userId: activity.userId,
            userName: activity.userName,
            userImage: activity.userImage,
            targetId: activity.targetId,
            targetType: activity.targetType,
            targetImage: activity.targetImage,
            message: activity.message,
            createdAt: activity.createdAt,
            isRead: true,
          );
        }
        activities.refresh();
        unreadCount.value = 0;
      }
    } catch (e) {
      Loggers.error('Error marking all activities as read: $e');
    }
  }

  /// Fetch unread activities count
  Future<void> fetchUnreadCount() async {
    try {
      final count = await _activityService.getUnreadActivitiesCount();
      unreadCount.value = count;
    } catch (e) {
      Loggers.error('Error fetching unread count: $e');
    }
  }

  /// Get activities grouped by date
  Map<String, List<UserActivity>> get groupedActivities {
    final Map<String, List<UserActivity>> grouped = {};
    
    for (final activity in activities) {
      if (activity.createdAt == null) continue;
      
      final date = activity.createdAt!;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final activityDate = DateTime(date.year, date.month, date.day);
      
      String key;
      if (activityDate == today) {
        key = 'Today';
      } else if (activityDate == yesterday) {
        key = 'Yesterday';
      } else {
        key = '${date.day}/${date.month}/${date.year}';
      }
      
      grouped[key] ??= [];
      grouped[key]!.add(activity);
    }
    
    return grouped;
  }
}

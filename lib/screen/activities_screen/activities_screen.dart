import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/activities_controller.dart';
import 'package:shortzz/common/widget/loader_widget.dart';
import 'package:shortzz/common/widget/my_refresh_indicator.dart';
import 'package:shortzz/model/activity/user_activity.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class ActivitiesScreen extends StatelessWidget {
  const ActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ActivitiesController());

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: scaffoldBackgroundColor(context),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: primaryTextColor(context)),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Activities',
          style: TextStyleCustom.outFitSemiBold600(
            fontSize: 18,
            color: primaryTextColor(context),
          ),
        ),
        actions: [
          Obx(() => controller.unreadCount.value > 0
              ? TextButton(
                  onPressed: controller.markAllAsRead,
                  child: Text(
                    'Mark all read',
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 14,
                      color: themeAccentSolid(context),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.activities.isEmpty) {
          return const Center(child: LoaderWidget());
        }

        if (controller.activities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 80,
                  color: secondaryTextColor(context),
                ),
                const SizedBox(height: 16),
                Text(
                  'No activities yet',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 18,
                    color: primaryTextColor(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'When people interact with your content,\nyou\'ll see it here',
                  style: TextStyleCustom.outFitRegular400(
                    fontSize: 14,
                    color: secondaryTextColor(context),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return MyRefreshIndicator(
          onRefresh: controller.refreshActivities,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: _getItemCount(controller),
            itemBuilder: (context, index) => _buildItem(context, controller, index),
          ),
        );
      }),
    );
  }

  int _getItemCount(ActivitiesController controller) {
    final grouped = controller.groupedActivities;
    int count = 0;
    for (final entry in grouped.entries) {
      count += 1 + entry.value.length; // 1 for header + activities count
    }
    if (controller.isLoadingMore.value) count += 1;
    return count;
  }

  Widget _buildItem(BuildContext context, ActivitiesController controller, int index) {
    final grouped = controller.groupedActivities;
    int currentIndex = 0;

    for (final entry in grouped.entries) {
      final dateKey = entry.key;
      final activities = entry.value;

      // Check if this is the date header
      if (currentIndex == index) {
        return _buildDateHeader(context, dateKey);
      }
      currentIndex++;

      // Check if this is one of the activities for this date
      if (index < currentIndex + activities.length) {
        final activityIndex = index - currentIndex;
        return _buildActivityItem(context, activities[activityIndex], controller);
      }
      currentIndex += activities.length;
    }

    // Loading more indicator
    if (controller.isLoadingMore.value && index == currentIndex) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: LoaderWidget()),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildDateHeader(BuildContext context, String date) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        date,
        style: TextStyleCustom.outFitSemiBold600(
          fontSize: 16,
          color: primaryTextColor(context),
        ),
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, UserActivity activity, ActivitiesController controller) {
    return InkWell(
      onTap: () => controller.markAsRead(activity),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: activity.isRead == false
              ? themeAccentSolid(context).withValues(alpha: 0.1)
              : scaffoldBackgroundColor(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: activity.isRead == false
                ? themeAccentSolid(context).withValues(alpha: 0.3)
                : textLightGrey(context),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // User Avatar
            CircleAvatar(
              radius: 20,
              backgroundColor: textLightGrey(context),
              backgroundImage: activity.userImage != null
                  ? NetworkImage(activity.userImage!)
                  : null,
              child: activity.userImage == null
                  ? Icon(
                      Icons.person,
                      color: secondaryTextColor(context),
                      size: 20,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            
            // Activity Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.getActivityMessage(),
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 14,
                      color: primaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    activity.getTimeAgo(),
                    style: TextStyleCustom.outFitRegular400(
                      fontSize: 12,
                      color: secondaryTextColor(context),
                    ),
                  ),
                ],
              ),
            ),
            
            // Content Thumbnail (if available)
            if (activity.targetImage != null) ...[
              const SizedBox(width: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  activity.targetImage!,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 40,
                      height: 40,
                      color: textLightGrey(context),
                      child: Icon(
                        activity.targetType == 'reel' ? Icons.play_arrow : Icons.image,
                        color: secondaryTextColor(context),
                        size: 20,
                      ),
                    );
                  },
                ),
              ),
            ],
            
            // Unread indicator
            if (activity.isRead == false) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: themeAccentSolid(context),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

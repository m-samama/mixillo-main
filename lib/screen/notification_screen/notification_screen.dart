import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shortzz/common/widget/custom_tab_switcher.dart';
import 'package:shortzz/common/widget/load_more_widget.dart';
import 'package:shortzz/common/widget/loader_widget.dart';
import 'package:shortzz/common/widget/no_data_widget.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/model/misc/activity_notification_model.dart';
import 'package:shortzz/model/misc/admin_notification_model.dart';
import 'package:shortzz/screen/notification_screen/notification_screen_controller.dart';
import 'package:shortzz/screen/notification_screen/widget/activity_notification_page.dart';
import 'package:shortzz/screen/notification_screen/widget/system_notification_page.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NotificationScreenController());
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: scaffoldBackgroundColor(context),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: GestureDetector(
                            onTap: () => Get.back(),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                              color: Color(0xFF1255b4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            LKey.notifications.tr,
                            style: TextStyleCustom.unboundedSemiBold600(
                                fontSize: 20, color: textDarkGrey(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: bgMediumGrey(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: CustomTabSwitcher(
                        items: [(LKey.activity.tr), (LKey.system.tr)],
                        selectedIndex: controller.selectedTabIndex,
                        margin: EdgeInsets.zero,
                        onTap: (index) {
                          controller.onTabChange(index);
                          controller.pageController.animateToPage(index,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.linear);
                        }),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              return PageView(
                controller: controller.pageController,
                onPageChanged: controller.onTabChange,
                children: [
                  /// Activity Notifications Page
                  _NotificationListWrapper<ActivityNotification>(
                      isLoading: controller.isActivityNotification.value,
                      isEmpty: controller.activityNotifications.isEmpty,
                      items: controller.activityNotifications,
                      itemBuilder: (context, data) => ActivityNotificationPage(
                          data: data, controller: controller),
                      loadMore: controller.fetchActivityNotifications),

                  /// Admin Notifications Page
                  _NotificationListWrapper<AdminNotificationData>(
                    isLoading: controller.isAdminNotification.value,
                    isEmpty: controller.adminNotifications.isEmpty,
                    items: controller.adminNotifications,
                    itemBuilder: (context, data) =>
                        SystemNotificationPage(data: data),
                    loadMore: controller.fetchAdminNotification,
                  ),
                ],
              );
            }),
          )
        ],
      ),
    );
  }
}

class _NotificationListWrapper<T> extends StatelessWidget {
  final bool isLoading;
  final bool isEmpty;
  final List<T> items;
  final Widget Function(BuildContext, T) itemBuilder;
  final Future<void> Function() loadMore;

  const _NotificationListWrapper({
    required this.isLoading,
    required this.isEmpty,
    required this.items,
    required this.itemBuilder,
    required this.loadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && isEmpty) {
      return const LoaderWidget();
    }

    return NoDataView(
      showShow: isEmpty,
      child: LoadMoreWidget(
        loadMore: loadMore,
        child: ListView.builder(
          padding: EdgeInsets.only(bottom: 20),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return itemBuilder(context, items[index]);
          },
        ),
      ),
    );
  }
}

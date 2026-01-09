import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/common/widget/my_refresh_indicator.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/screen/profile_screen/profile_screen_controller.dart';
import 'package:shortzz/screen/profile_screen/widget/profile_page_view.dart';
import 'package:shortzz/screen/profile_screen/widget/profile_tab_bar_view.dart';
import 'package:shortzz/screen/profile_screen/widget/profile_user_header.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class ProfileScreen extends StatelessWidget {
  final User? user;
  final bool isTopBarVisible;
  final bool isDashBoard;
  final bool showPostSheet;
  final Function(User? user)? onUserUpdate;

  ProfileScreen(
      {super.key, this.user, this.isTopBarVisible = true, this.isDashBoard = false, this.showPostSheet = false, this.onUserUpdate});

  @override
  Widget build(BuildContext context) {
    ProfileScreenController controller = Get.put(
      ProfileScreenController(user.obs, onUserUpdate), 
      tag: isDashBoard ? ProfileScreenController.tag : "${DateTime.now().millisecondsSinceEpoch}"
    );
    
    return Obx(() {
      // Determine tab count based on whether it's own profile
      final isOwnProfile = controller.userData.value?.id?.toString() == 
          SessionManager.instance.getUserID().toString();
      final tabCount = isOwnProfile ? 3 : 2;
      
      return Scaffold(
        body: PopScope(
          onPopInvokedWithResult: (didPop, result) {
            controller.adsController.showInterstitialAdIfAvailable(isPopScope: true);
          },
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Obx(() => _TopViewForOtherUser(
                    user: controller.userData.value,
                    isTopBarVisible: isTopBarVisible,
                    controller: controller)),
                Expanded(
                  child: DefaultTabController(
                    length: tabCount,
                    child: MyRefreshIndicator(
                      depth: 2,
                      onRefresh: controller.onRefresh,
                      child: NestedScrollView(
                        headerSliverBuilder: (context, _) {
                          return [
                            SliverList(
                              delegate: SliverChildListDelegate([
                                ProfileUserHeader(controller: controller)
                              ]),
                            ),
                          ];
                        },
                        body: Column(
                          children: [
                            ProfileTabs(controller: controller),
                            ProfilePageView(controller: controller)
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _TopViewForOtherUser extends StatelessWidget {
  final User? user;
  final bool isTopBarVisible;
  final ProfileScreenController controller;

  const _TopViewForOtherUser(
      {this.user, required this.isTopBarVisible, required this.controller});

  @override
  Widget build(BuildContext context) {
    return isTopBarVisible
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scaffoldBackgroundColor(context),
                  scaffoldBackgroundColor(context).withValues(alpha: 0.95),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: scaffoldBackgroundColor(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.1),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        controller.adsController.showInterstitialAdIfAvailable();
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: textDarkGrey(context),
                        ),
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: scaffoldBackgroundColor(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.black.withValues(alpha: 0.08),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      user?.username ?? '',
                      style: TextStyleCustom.unboundedMedium500(
                        color: textDarkGrey(context),
                        fontSize: 16,
                      ).copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 48), // Balance the back button
              ],
            ),
          )
        : const SizedBox();
  }
}

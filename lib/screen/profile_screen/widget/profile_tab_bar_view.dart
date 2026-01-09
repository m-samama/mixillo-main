import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/screen/profile_screen/profile_screen_controller.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/theme_res.dart';

class ProfileTabs extends StatelessWidget {
  final ProfileScreenController controller;

  const ProfileTabs({super.key, required this.controller});

  bool get _isOwnProfile {
    return controller.userData.value?.id?.toString() == SessionManager.instance.getUserID().toString();
  }

  int get _tabCount => _isOwnProfile ? 3 : 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => Stack(
            children: [
              Container(height: .5, color: textLightGrey(context)),
              AnimatedAlign(
                alignment: _getTabAlignment(),
                duration: const Duration(milliseconds: 300),
                child: Container(
                  height: 1,
                  width: Get.width / _tabCount - 80 / _tabCount,
                  color: themeAccentSolid(context),
                  margin: EdgeInsets.symmetric(horizontal: 40.0 / _tabCount),
                ),
              ),
            ],
          ),
        ),
        TabBar(
            onTap: (value) {
              controller.userData.value?.checkIsBlocked(() {
                controller.onTabChanged(value);
              controller.pageController.animateToPage(value,
                  duration: const Duration(milliseconds: 300), curve: Curves.linear);
              });
            },
            indicatorColor: Colors.transparent,
            tabs: _buildTabs(context)),
        Container(height: .5, color: textLightGrey(context)),
      ],
    );
  }

  AlignmentDirectional _getTabAlignment() {
    if (!_isOwnProfile) {
      return controller.selectedTabIndex.value == 1
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart;
    } else {
      // For 3 tabs
      switch (controller.selectedTabIndex.value) {
        case 0:
          return AlignmentDirectional.centerStart;
        case 1:
          return AlignmentDirectional.center;
        case 2:
          return AlignmentDirectional.centerEnd;
        default:
          return AlignmentDirectional.centerStart;
      }
    }
  }

  List<Widget> _buildTabs(BuildContext context) {
    List<Widget> tabs = [];
    
    // Tab 0: Reels
    tabs.add(_buildTabItem(context, 0, AssetRes.icReel));
    
    // Tab 1: Posts
    tabs.add(_buildTabItem(context, 1, AssetRes.icPost));
    
    // Tab 2: Activities (only for own profile)
    if (_isOwnProfile) {
      tabs.add(_buildTabItem(context, 2, Icons.notifications_outlined, isIcon: true));
    }
    
    return tabs;
  }

  Widget _buildTabItem(BuildContext context, int index, dynamic iconData, {bool isIcon = false}) {
    return Obx(() {
      final color = controller.selectedTabIndex.value == index
          ? themeAccentSolid(context)
          : disableGrey(context);
      
      if (isIcon) {
        return Tab(
          icon: Icon(
            iconData,
            size: 28,
            color: color,
          ),
        );
      } else {
        return Tab(
          icon: Image.asset(
            iconData,
            height: 50,
            width: 35,
            color: color,
          ),
        );
      }
    });
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:proste_indexed_stack/proste_indexed_stack.dart';
import 'package:shortzz/common/widget/banner_ads_custom.dart';
import 'package:shortzz/common/widget/visitor_overlay_wrapper.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/screen/dashboard_screen/dashboard_screen_controller.dart';
import 'package:shortzz/screen/explore_screen/explore_screen.dart';
import 'package:shortzz/screen/feed_screen/feed_screen.dart';
import 'package:shortzz/screen/home_screen/home_screen.dart';
import 'package:shortzz/screen/live_stream/live_stream_search_screen/live_stream_search_screen.dart';
import 'package:shortzz/screen/profile_screen/profile_screen.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

import '../shop_screen/shop_screen.dart';

class DashboardScreen extends StatelessWidget {
  final User? myUser;

  const DashboardScreen({super.key, this.myUser});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardScreenController());
    
    // Configure system UI for better navigation bar compatibility
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        systemNavigationBarColor: blackPure(context),
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    
    return VisitorOverlayWrapper(
      child: Scaffold(
        backgroundColor: scaffoldBackgroundColor(context),
        resizeToAvoidBottomInset: false, // Changed to false to prevent bottom overflow
        extendBody: false, // Changed to false to prevent navigation bar overlap
        body: Obx((){
          return Column(
            children: [
              Expanded(
                child: ProsteIndexedStack(
                  index: controller.selectedPageIndex.value,
                  children: [
                    IndexedStackChild(child: const HomeScreen(), preload: true),
                    IndexedStackChild(child: FeedScreen(myUser: myUser), preload: true),
                    IndexedStackChild(child: const ExploreScreen(), preload: true),
                  IndexedStackChild(child: ProfileScreen(isDashBoard: true, user: myUser, isTopBarVisible: false), preload: true),
                  IndexedStackChild(child: const LiveStreamSearchScreen(), preload: true),
                  IndexedStackChild(child: const ShopScreen(), preload: true),
                  IndexedStackChild(child: ProfileScreen(isDashBoard: true, user: myUser, isTopBarVisible: false), preload: true)
                ],
              ),
            ),
            if (controller.selectedPageIndex.value != 0)
              const BannerAdsCustom(),
          ],
        );
        }),
        bottomNavigationBar: _buildBottomNavigationBar(context, controller),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context, DashboardScreenController controller) {
    return Obx(() {
      PostUploadingProgress postUpload = controller.postProgress.value;
      bool isPostUploading = postUpload.uploadType == UploadType.none ? false : true;
      
      return Stack(
        clipBehavior: Clip.none,
        children: [
          // Extended background to cover any edge bleeding
          Positioned(
            left: -20,
            right: -20,
            bottom: -20,
            top: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
            ),
          ),
          // Main navigation content
          Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.9),
                  blurRadius: 40,
                  offset: const Offset(0, -10),
                  spreadRadius: 5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF1A1A1A),
                      Colors.black,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      // Modern indicator line
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 72,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            controller.bottomIconList.length,
                            (index) {
                              return _buildModernBottomNavItem(context, controller, index, isPostUploading);
                            },
                          ),
                        ),
                      ),
                      // Upload progress bar
                      LayoutBuilder(builder: (context, constraints) {
                        double progress = postUpload.progress;
                        return AnimatedContainer(
                          height: isPostUploading ? 3 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: Stack(
                            children: [
                              Container(
                                height: 3,
                                width: constraints.maxWidth,
                                decoration: BoxDecoration(color: textDarkGrey(context)),
                              ),
                              AnimatedContainer(
                                height: 3,
                                width: constraints.maxWidth - progress,
                                duration: const Duration(milliseconds: 250),
                                decoration: BoxDecoration(color: textDarkGrey(context)),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildModernBottomNavItem(BuildContext context, DashboardScreenController controller, int index, bool isPostUploading) {
    return Obx(() {
      final isSelected = controller.selectedPageIndex.value == index;
      final scaleValue = isSelected ? controller.scaleValue.value : 1.0;
      final iconPath = controller.bottomIconList[index];
      final label = controller.bottomIconLabels[index];
      final isCreateButton = index == 3;
      final isLoggedIn = SessionManager.instance.isLogin();
      
      // For non-logged users, make all tabs except home (index 0) appear disabled
      final isDisabled = !isLoggedIn && index != 0;

      return Expanded(
        child: GestureDetector(
          onTap: () => controller.onChanged(index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: scaleValue,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    width: isSelected ? 48 : 40,
                    height: isSelected ? 48 : 40,
                    padding: EdgeInsets.all(isCreateButton ? 8 : 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
                      gradient: (isSelected || isCreateButton) && !isDisabled
                          ? StyleRes.themeGradient 
                          : null,
                      color: isDisabled 
                          ? Colors.white.withValues(alpha: 0.05)
                          : isCreateButton && !isSelected 
                              ? StyleRes.themeGradient.colors.first.withValues(alpha: 0.15)
                              : isSelected 
                                  ? null
                                  : Colors.white.withValues(alpha: 0.05),
                      border: isSelected && !isDisabled
                          ? null
                          : Border.all(
                              color: isDisabled 
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : Colors.white.withValues(alpha: 0.1),
                              width: 1,
                            ),
                      boxShadow: isSelected && !isDisabled ? [
                        BoxShadow(
                          color: StyleRes.themeGradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ] : null,
                    ),
                    child: iconPath.isEmpty 
                        ? Icon(
                            Icons.shopping_cart_outlined,
                            size: 22,
                            color: isDisabled 
                                ? Colors.white.withValues(alpha: 0.3)
                                : (isSelected || isCreateButton) 
                                    ? Colors.white 
                                    : Colors.white.withValues(alpha: 0.7),
                          )
                        : Image.asset(
                            iconPath,
                            width: 22,
                            height: 22,
                            color: isDisabled 
                                ? Colors.white.withValues(alpha: 0.3)
                                : (isSelected || isCreateButton) 
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.7),
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyleCustom.outFitRegular400(
                    fontSize: isSelected ? 11 : 10,
                    color: isDisabled 
                        ? Colors.white.withValues(alpha: 0.3)
                        : isSelected 
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.7),
                  ).copyWith(
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

}

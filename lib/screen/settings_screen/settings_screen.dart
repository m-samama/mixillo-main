import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';



import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/screen/blocked_user_screen/blocked_user_screen.dart';
import 'package:shortzz/screen/coin_wallet_screen/coin_wallet_screen.dart';
import 'package:shortzz/screen/edit_profile_screen/edit_profile_screen.dart';
import 'package:shortzz/screen/qr_code_screen/qr_code_screen.dart';
import 'package:shortzz/screen/saved_post_screen/saved_post_screen.dart';
import 'package:shortzz/screen/select_language_screen/select_language_screen.dart';
import 'package:shortzz/screen/settings_screen/settings_screen_controller.dart';
import 'package:shortzz/screen/settings_screen/widget/notifications_page.dart';

import 'package:shortzz/screen/subscription_screen/subscription_screen.dart';
import 'package:shortzz/screen/term_and_privacy_screen/term_and_privacy_screen.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class SettingsScreen extends StatelessWidget {
  final Function(User? user)? onUpdateUser;

  const SettingsScreen({super.key, this.onUpdateUser});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsScreenController());
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0eb0e7).withValues(alpha: 0.05),
              scaffoldBackgroundColor(context),
            ],
          ),
        ),
        child: Column(
          children: [
            // Modern app bar
            Container(
              padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0eb0e7).withValues(alpha: 0.1),
                    scaffoldBackgroundColor(context),
                  ],
                ),
              ),
              child: Row(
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
                        onTap: () => Get.back(),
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
                  const SizedBox(width: 16),
                  Text(
                    LKey.settings.tr,
                    style: TextStyleCustom.unboundedSemiBold600(
                      fontSize: 24,
                      color: textDarkGrey(context),
                    ).copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 100, left: 20, right: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    
                    // Subscription card
                    _ModernSubscriptionCard(
                      controller: controller, 
                      onUpdateUser: onUpdateUser,
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Personal section
                    _ModernSectionLabel(title: LKey.personal.tr.toUpperCase()),
                    _ModernSettingCard(
                      children: [
                        _ModernSettingItem(
                          icon: Icons.edit_outlined,
                          title: LKey.editProfile.tr,
                          onTap: () {
                            Get.to(() => EditProfileScreen(onUpdateUser: onUpdateUser));
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.bookmark_outline,
                          title: LKey.savedPosts.tr,
                          onTap: () {
                            Get.to(() => const SavedPostScreen());
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.language_outlined,
                          title: LKey.languages.tr,
                          onTap: () {
                            Get.to(() => const SelectLanguageScreen(
                              languageNavigationType: LanguageNavigationType.fromSetting));
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.block_outlined,
                          title: LKey.blockedUsers.tr,
                          onTap: () {
                            Get.to(() => const BlockedUserScreen());
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.qr_code_outlined,
                          title: LKey.myQrCode.tr,
                          onTap: () {
                            Get.to(() => const QrCodeScreen());
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.account_balance_wallet_outlined,
                          title: LKey.coinWallet.tr,
                          onTap: () {
                            Get.to(() => const CoinWalletScreen());
                          },
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // Privacy section
                    _ModernSectionLabel(title: LKey.privacy.tr.toUpperCase()),
                    _ModernSettingCard(
                      children: [
                        Obx(() => _ModernSettingItem(
                          icon: Icons.visibility_outlined,
                          title: LKey.whoCanSeePosts.tr,
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: Text(
                              controller.selectedWhoCanSeePost.value.title,
                              style: TextStyleCustom.outFitRegular400(
                                fontSize: 14,
                                color: textDarkGrey(context),
                              ),
                            ),
                          ),
                          onTap: () {
                            // Handle dropdown selection
                          },
                        )),
                        Obx(() => _ModernSettingItem(
                          icon: Icons.people_outline,
                          title: LKey.showMyFollowings.tr,
                          trailing: _ModernToggle(
                            isOn: (controller.myUser.value?.showMyFollowing == 1),
                            onChanged: (value) {
                              controller.onChangedToggle(value, SettingToggle.showMyFollowings);
                            },
                          ),
                        )),
                        Obx(() => _ModernSettingItem(
                          icon: Icons.message_outlined,
                          title: LKey.showChatBtn.tr,
                          trailing: _ModernToggle(
                            isOn: (controller.myUser.value?.receiveMessage == 1),
                            onChanged: (value) async {
                              controller.onChangedToggle(value, SettingToggle.receiveMessage);
                            },
                          ),
                        )),
                        _ModernSettingItem(
                          icon: Icons.notifications_outlined,
                          title: LKey.notifications.tr,
                          onTap: () {
                            Get.to(() => const NotificationsPage());
                          },
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 30),
                    
                    // General section
                    _ModernSectionLabel(title: LKey.general.tr.toUpperCase()),
                    _ModernSettingCard(
                      children: [
                        _ModernSettingItem(
                          icon: Icons.description_outlined,
                          title: LKey.termsOfUse.tr,
                          onTap: () {
                            Get.to(() => const TermAndPrivacyScreen(
                              type: TermAndPrivacyType.termAndCondition));
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.privacy_tip_outlined,
                          title: LKey.privacyPolicy.tr,
                          onTap: () {
                            Get.to(() => const TermAndPrivacyScreen(
                              type: TermAndPrivacyType.privacyPolicy));
                          },
                        ),
                        _ModernSettingItem(
                          icon: Icons.logout_outlined,
                          title: LKey.logOut.tr,
                          onTap: controller.onLogout,
                          isDestructive: false,
                        ),
                        _ModernSettingItem(
                          icon: Icons.delete_outline,
                          title: LKey.deleteAccount.tr,
                          onTap: controller.onDeleteAccount,
                          isDestructive: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubscriptionCard extends StatefulWidget {
  final SettingsScreenController controller;
  final Function(User? user)? onUpdateUser;

  const SubscriptionCard(
      {super.key, required this.controller, this.onUpdateUser});

  @override
  State<SubscriptionCard> createState() => _SubscriptionCardState();
}

class _SubscriptionCardState extends State<SubscriptionCard> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isVerify = widget.controller.myUser.value?.isVerify == 1;
      return InkWell(
        onTap: () {
          if (!isVerify) {
            Get.to<bool>(
                    () => SubscriptionScreen(onUpdateUser: widget.onUpdateUser))
                ?.then((value) {
              if (value == true) {
                widget.controller.myUser.update((val) => val?.isVerify = 1);
              }
            });
          }
        },
        child: Container(
          height: 47,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          margin: const EdgeInsets.all(5),
          decoration: ShapeDecoration(
              shape: SmoothRectangleBorder(
                  borderRadius:
                      SmoothBorderRadius(cornerRadius: 7, cornerSmoothing: 1)),
              gradient: StyleRes.themeGradient),
          child: Row(
            spacing: 11,
            children: [
              Image.asset(AssetRes.icPro, width: 24, height: 24),
              Expanded(
                child: RichText(
                  text: TextSpan(
                      text: isVerify ? LKey.youAre.tr : LKey.become.tr,
                      style: TextStyleCustom.outFitRegular400(
                          color: whitePure(context), fontSize: 15),
                      children: [
                        TextSpan(
                            text: ' ${LKey.plus.tr} ',
                            style: TextStyleCustom.outFitExtraBold800(
                                color: whitePure(context), fontSize: 15)),
                        TextSpan(
                            text: isVerify ? LKey.member.tr : '',
                            style: TextStyleCustom.outFitRegular400(
                                color: whitePure(context), fontSize: 15)),
                      ]),
                ),
              ),
              if (!isVerify)
                Image.asset(AssetRes.icForwardArrow,
                    width: 24, height: 20, color: whitePure(context))
            ],
          ),
        ),
      );
    });
  }
}

class SettingLabel extends StatelessWidget {
  final String title;

  const SettingLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 39,
      width: double.infinity,
      color: bgMediumGrey(context),
      alignment: AlignmentDirectional.centerStart,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      margin: const EdgeInsets.symmetric(vertical: 1),
      child: Text(
        title.tr.toUpperCase(),
        style: TextStyleCustom.outFitMedium500(
                fontSize: 13, color: textLightGrey(context))
            .copyWith(letterSpacing: 2),
      ),
    );
  }
}

// Modern subscription card
class _ModernSubscriptionCard extends StatefulWidget {
  final SettingsScreenController controller;
  final Function(User? user)? onUpdateUser;

  const _ModernSubscriptionCard({required this.controller, this.onUpdateUser});

  @override
  State<_ModernSubscriptionCard> createState() => _ModernSubscriptionCardState();
}

class _ModernSubscriptionCardState extends State<_ModernSubscriptionCard> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      bool isVerify = widget.controller.myUser.value?.isVerify == 1;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: StyleRes.themeGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1255b4).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (!isVerify) {
                Get.to<bool>(() => SubscriptionScreen(onUpdateUser: widget.onUpdateUser))
                    ?.then((value) {
                  if (value == true) {
                    widget.controller.myUser.update((val) => val?.isVerify = 1);
                  }
                });
              }
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.workspace_premium,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isVerify ? 'You are Premium' : 'Upgrade to Premium',
                          style: TextStyleCustom.outFitRegular400(
                            color: Colors.white,
                            fontSize: 16,
                          ).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isVerify 
                            ? 'Enjoying premium features'
                            : 'Unlock exclusive features',
                          style: TextStyleCustom.outFitRegular400(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isVerify)
                    const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white,
                      size: 16,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

// Modern section label
class _ModernSectionLabel extends StatelessWidget {
  final String title;

  const _ModernSectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyleCustom.outFitMedium500(
          fontSize: 14,
          color: textLightGrey(context),
        ).copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// Modern setting card container
class _ModernSettingCard extends StatelessWidget {
  final List<Widget> children;

  const _ModernSettingCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children.map((child) => child).toList(),
      ),
    );
  }
}

// Modern setting item
class _ModernSettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isDestructive;

  const _ModernSettingItem({
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.red : textDarkGrey(context);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDestructive 
                    ? Colors.red.withValues(alpha: 0.1)
                    : const Color(0xFF1255b4).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isDestructive 
                    ? Colors.red
                    : const Color(0xFF1255b4),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyleCustom.outFitRegular400(
                    fontSize: 16,
                    color: color,
                  ).copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (trailing != null) 
                trailing!
              else if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: textLightGrey(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Modern toggle
class _ModernToggle extends StatelessWidget {
  final bool isOn;
  final ValueChanged<bool> onChanged;

  const _ModernToggle({
    required this.isOn,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!isOn),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isOn ? StyleRes.themeGradient : null,
          color: isOn ? null : Colors.grey.withValues(alpha: 0.3),
          border: Border.all(
            color: isOn 
              ? Colors.transparent
              : Colors.grey.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

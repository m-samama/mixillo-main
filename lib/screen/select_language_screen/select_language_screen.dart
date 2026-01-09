import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/widget/custom_app_bar.dart';
import 'package:shortzz/common/widget/text_button_custom.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/screen/select_language_screen/select_language_screen_controller.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

import '../../common/widget/gradient_text.dart';
import '../../utilities/style_res.dart';
import '../auth_screen/login_screen.dart';

enum LanguageNavigationType { fromStart, fromSetting }

class SelectLanguageScreen extends StatelessWidget {
  final LanguageNavigationType languageNavigationType;

  const SelectLanguageScreen({super.key, required this.languageNavigationType});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SelectLanguageScreenController(languageNavigationType));
    return Scaffold(
      body: Stack(
        children: [
          //const ThemeBlurBg(),
          SafeArea(
            top: false,
            child: Column(
              children: [
                switch (languageNavigationType) {
                  LanguageNavigationType.fromStart => SafeArea(
                    child: Container(
                      padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            padding: const EdgeInsets.all(15),
                            decoration: ShapeDecoration(
                                color: whitePure(context).withValues(alpha: .1),
                                shape: SmoothRectangleBorder(
                                  borderRadius: SmoothBorderRadius(cornerRadius: 15),
                                )),
                            child: Image.asset(AssetRes.icLanguage),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(LKey.select.tr.toUpperCase(), style: TextStyleCustom.unboundedBlack900(fontSize: 25, color: textDarkGrey(context)).copyWith(letterSpacing: -.2)),
                                GradientText(
                                  LKey.language.tr.toUpperCase(),
                                  gradient: StyleRes.themeGradient,
                                  style: TextStyleCustom.unboundedBlack900(fontSize: 25, color: textDarkGrey(context)).copyWith(letterSpacing: -.2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  LanguageNavigationType.fromSetting => CustomAppBar(
                      title: LKey.languages.tr, titleStyle: TextStyleCustom.unboundedSemiBold600(fontSize: 15, color: whitePure(context)), bgColor: Colors.transparent, iconColor: whitePure(context)),
                },
                Expanded(
                  child: ListView.builder(
                      itemCount: controller.languages.length,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 25),
                      itemBuilder: (context, index) {
                        Language language = controller.languages[index];
                        return Obx(() {
                          bool isSelected = language == controller.selectedLanguage.value;
                          return Container(
                            height: 60,
                            alignment: Alignment.center,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            decoration: ShapeDecoration(
                              shape: SmoothRectangleBorder(borderRadius: SmoothBorderRadius(cornerRadius: 10, cornerSmoothing: 1),
                                side: isSelected ? BorderSide(color: whitePure(context)) : const BorderSide(color: Colors.transparent),
                              ),
                              color: Colors.grey.withValues(alpha: isSelected ? .4 : 0),
                            ),
                            child: RadioListTile<Language?>(
                                value: language,
                                groupValue: controller.selectedLanguage.value,
                                activeColor: whitePure(context),
                                fillColor: WidgetStatePropertyAll(blackPure(context)),
                                splashRadius: 0,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                dense: true,
                                onChanged: controller.onLanguageChange,
                                visualDensity: const VisualDensity(
                                  horizontal: VisualDensity.minimumDensity,
                                  vertical: VisualDensity.minimumDensity,
                                ),
                                contentPadding: EdgeInsets.zero,
                                title: Text(language.localizedTitle ?? '', style: TextStyleCustom.outFitLight300(fontSize: 15, color: blackPure(context)),),
                                subtitle: Text(
                                  language.title ?? '',
                                  style: TextStyleCustom.outFitMedium500(
                                      fontSize: 17, color: blackPure(context)),
                                )),
                          );
                        },
                        );
                      }),
                ),
                if (languageNavigationType == LanguageNavigationType.fromStart)
                  TextButtonCustom(
                    onTap: () {
                      Get.off(() => const LoginScreen());
                    },
                    title: LKey.continueText.tr,
                    backgroundColor: textDarkGrey(context),
                    titleColor: whitePure(context),
                    margin: const EdgeInsets.all(15),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
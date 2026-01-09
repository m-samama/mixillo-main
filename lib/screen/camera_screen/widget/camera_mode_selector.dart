import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/screen/camera_screen/camera_screen_controller.dart';
import 'package:shortzz/screen/create_feed_screen/create_feed_screen.dart';
import 'package:shortzz/screen/live_stream/create_live_stream_screen/create_live_stream_screen.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

enum CameraMode {
  feed,
  story,
  reels,
  live;

  String get title {
    switch (this) {
      case CameraMode.feed:
        return LKey.feed.tr;
      case CameraMode.story:
        return LKey.story.tr;
      case CameraMode.reels:
        return LKey.reels.tr;
      case CameraMode.live:
        return LKey.goLive.tr;
    }
  }
}

class CameraModeSelector extends StatefulWidget {
  final CameraScreenController controller;
  
  const CameraModeSelector({super.key, required this.controller});

  @override
  State<CameraModeSelector> createState() => _CameraModeSelectorState();
}

class _CameraModeSelectorState extends State<CameraModeSelector> {
  final RxInt _currentMode = 2.obs; // Start with reels (index 2)
  
  final List<CameraMode> _modes = [
    CameraMode.feed,
    CameraMode.story,
    CameraMode.reels,
    CameraMode.live,
  ];

  void _onModeChanged(int index) {
    _currentMode.value = index;
    final selectedMode = _modes[index];
    
    // Handle mode-specific logic
    switch (selectedMode) {
      case CameraMode.feed:
        // Navigate to feed creation
        Get.back(); // Close camera
        Get.to(() => CreateFeedScreen(
          createType: CreateFeedType.feed,
          onAddPost: ({post, type}) {},
        ));
        break;
      case CameraMode.story:
        // Switch camera to story mode
        widget.controller.switchToStoryMode();
        break;
      case CameraMode.reels:
        // Switch camera to reels mode  
        widget.controller.switchToReelsMode();
        break;
      case CameraMode.live:
        // Navigate to live stream
        Get.back(); // Close camera
        Get.to(() => const CreateLiveStreamScreen());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_modes.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: GestureDetector(
            onTap: () => _onModeChanged(index),
            child: Obx(() => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: _currentMode.value == index 
                    ? whitePure(context).withValues(alpha: 0.25)
                    : Colors.transparent,
                border: _currentMode.value == index
                    ? Border.all(color: whitePure(context).withValues(alpha: 0.5), width: 1)
                    : null,
              ),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyleCustom.outFitMedium500(
                  fontSize: _currentMode.value == index ? 13 : 11,
                  color: _currentMode.value == index 
                      ? whitePure(context)
                      : whitePure(context).withValues(alpha: 0.7),
                ),
                child: Text(
                  _modes[index].title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )),
          ),
        );
      }),
    );
  }
}

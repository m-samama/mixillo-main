import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shortzz/common/controller/ads_controller.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/common/controller/firebase_firestore_controller.dart';
import 'package:shortzz/common/manager/haptic_manager.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/common/widget/confirmation_dialog.dart';
import 'package:shortzz/languages/languages_keys.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/model/livestream/app_user.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:shortzz/model/livestream/livestream_user_state.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/screen/gift_sheet/send_gift_sheet.dart';
// ignore: unused_import
import 'package:shortzz/screen/live_stream/real_zego_uikit_simple.dart';
import 'package:shortzz/utilities/asset_res.dart';
import 'package:shortzz/utilities/firebase_const.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class LivestreamScreenController extends BaseController {
  // MIGRATION TO ZEGOCLOUD UIKIT - This controller now redirects to UIKit components
  // Legacy SDK implementation removed - using ZegoUIKit prebuilt components instead
  
  FirebaseFirestore db = FirebaseFirestore.instance;
  
  // Safe initialization of controllers
  FirebaseFirestoreController get firestoreController {
    if (!Get.isRegistered<FirebaseFirestoreController>()) {
      Get.put(FirebaseFirestoreController());
    }
    return Get.find<FirebaseFirestoreController>();
  }
  
  AdsController get adsController {
    if (!Get.isRegistered<AdsController>()) {
      Get.put(AdsController());
    }
    return Get.find<AdsController>();
  }

  Timer? timer;
  Function? onLikeTap;

  Setting? get setting => SessionManager.instance.getSettings();
  int get myUserId => SessionManager.instance.getUserID();

  RxBool isPlayerMute = false.obs;
  RxBool isTextEmpty = true.obs;
  bool isHost;

  StreamSubscription<DocumentSnapshot<Livestream>>? liveStreamDocListener;
  TextEditingController textCommentController = TextEditingController();

  Widget? hostPreview;
  Rx<User?> get myUser => SessionManager.instance.getUser().obs;
  Rx<Livestream> liveData;
  
  // Video player for dummy streams
  Rx<VideoPlayerController?> videoPlayerController = Rx(null);
  
  // Audio players for UI feedback
  AudioPlayer countdownPlayer = AudioPlayer();
  AudioPlayer battleStartPlayer = AudioPlayer();
  AudioPlayer winAudioPlayer = AudioPlayer();

  // Firebase collections
  DocumentReference get liveStreamDocRef =>
      db.collection(FirebaseConst.liveStreams).doc(liveData.value.roomID);

  CollectionReference get liveStreamUsersRef =>
      db.collection(FirebaseConst.appUsers);

  LivestreamScreenController(this.liveData, this.isHost, {this.hostPreview});

  @override
  void onInit() {
    super.onInit();
    
    // For dummy video streams, use video player
    if (liveData.value.isDummyLive == 1) {
      initVideoPlayer();
      return;
    }

    // For real live streams, redirect to UIKit implementation
    _redirectToUIKitImplementation();
    
    // Initialize audio players for UI feedback
    initAudioPlayer();
    WakelockPlus.enable();
  }

  @override
  void onClose() {
    super.onClose();
    WakelockPlus.disable();
    timer?.cancel();
    videoPlayerController.value?.dispose();
    liveStreamDocListener?.cancel();
    countdownPlayer.dispose();
    winAudioPlayer.dispose();
    battleStartPlayer.dispose();
  }

  /// Redirects to the new ZegoUIKit implementation
  void _redirectToUIKitImplementation() {
    // Get user data
    User? currentUser = myUser.value;
    if (currentUser == null) {
      showSnackBar('User data not available. Please try again.');
      return;
    }
    
    // Close current screen and open UIKit implementation
    Get.back();
    
    // Navigate to UIKit-based live streaming
    Get.to(() => RealZegoUIKitSimple(
      liveID: liveData.value.roomID ?? '${myUserId}_${DateTime.now().millisecondsSinceEpoch}',
      isHost: isHost,
      user: UserModel.fromJson(currentUser.toJson()), // Convert User to UserModel
      livestreamData: liveData.value,
    ));
    
    showSnackBar('Redirecting to improved live streaming experience...');
  }

  /// Initialize video player for dummy streams
  Future<void> initVideoPlayer() async {
    final url = liveData.value.dummyUserLink ?? '';
    if (url.isEmpty) return;

    await videoPlayerController.value?.dispose();
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    isPlayerMute.value = false;

    try {
      await controller.initialize();
      controller
        ..setLooping(true)
        ..play();

      videoPlayerController.value = controller;
    } on PlatformException catch (e) {
      showSnackBar(e.message);
      Loggers.error(e);
    }
  }

  /// Initialize audio players for UI feedback
  void initAudioPlayer() {
    countdownPlayer.setAsset(AssetRes.endCountdown);
    battleStartPlayer.setAsset(AssetRes.battleStart);
    winAudioPlayer.setAsset(AssetRes.winSound);
  }

  /// Toggle video player audio
  void togglePlayerAudioToggle() {
    videoPlayerController.value?.setVolume(isPlayerMute.value ? 1 : 0);
    isPlayerMute.value = !isPlayerMute.value;
  }

  /// Handle like button tap
  void onLikeButtonTap() async {
    HapticManager.shared.light();
    showSnackBar('Like functionality moved to UIKit implementation');
  }

  /// Handle text comment send
  void onTextCommentSend() {
    String comment = textCommentController.text.trim();
    textCommentController.clear();
    isTextEmpty.value = true;
    if (comment.isEmpty) return;
    
    showSnackBar('Comment functionality moved to UIKit implementation');
  }

  /// Handle close button for audience
  void onCloseAudienceBtn() {
    HapticManager.shared.light();
    Get.bottomSheet(ConfirmationSheet(
        title: LKey.exitLiveStreamTitle.tr,
        description: LKey.exitLiveStreamDescription.tr,
        onTap: () async {
          adsController.showInterstitialAdIfAvailable();
          Get.back();
        }));
  }

  /// Handle stream ended
  void streamEnded() {
    Get.back();
    showSnackBar('Stream ended - redirecting to UIKit implementation for future streams');
  }

  // Legacy method stubs to maintain compatibility with existing UI widgets
  // These redirect users to the UIKit implementation
  
  void toggleCamera() => _showUIKitRedirectMessage();
  void toggleFlipCamera() => _showUIKitRedirectMessage();
  void toggleMic(bool isMuted) => _showUIKitRedirectMessage();
  void toggleVideo(bool isVideoOn) => _showUIKitRedirectMessage();
  void toggleStreamAudio(int? streamId) => _showUIKitRedirectMessage();
  void onGiftTap(GiftType type, {BattleView battleViewType = BattleView.red, List<AppUser> users = const []}) => _showUIKitRedirectMessage();
  void onVideoRequestSend(Livestream liveData) => _showUIKitRedirectMessage();
  void onInvite(AppUser? user, {bool isInvited = false}) => _showUIKitRedirectMessage();
  void coHostVideoToggle(dynamic state) => _showUIKitRedirectMessage();
  void coHostAudioToggle(dynamic state) => _showUIKitRedirectMessage();
  void coHostDelete(dynamic state) => _showUIKitRedirectMessage();
  void closeCoHostStream(int? streamId) => _showUIKitRedirectMessage();
  void reportUser(int? userId) => _showUIKitRedirectMessage();
  void onStopButtonTap() => _showUIKitRedirectMessage();
  void hostEndStream() => _showUIKitRedirectMessage();
  void startBattle() => _showUIKitRedirectMessage();
  void battleRunning() => _showUIKitRedirectMessage();
  void handleRequestResponse({required AppUser? user, required bool isRefused, dynamic comment}) => _showUIKitRedirectMessage();
  
  // Firebase methods - redirect to UIKit
  Future<void> updateLiveStreamData({
    dynamic battleType,
    dynamic type,
    int? battleCreatedAt,
    int? battleDuration,
    int watchingCount = 0,
    dynamic coHostId,
  }) async => _showUIKitRedirectMessage();
  
  Future<void> updateUserStateToFirestore(int? userId,
      {dynamic type,
      bool? isMuted,
      bool? isVideoOn,
      int? battleCoin,
      int? liveCoin,
      bool? isFollow,
      int? joinTime,
      int? currentBattleCoin}) async => _showUIKitRedirectMessage();
  
  void startMinViewerTimeoutCheck() => _showUIKitRedirectMessage();
  
  void _showUIKitRedirectMessage() {
    showSnackBar('This feature is available in the new UIKit implementation');
  }

  // Legacy properties for compatibility
  Timer? minViewerTimeoutTimer;
  int get minViewersThreshold => setting?.liveMinViewers ?? 0;
  int get timeoutMinutes => setting?.liveTimeout ?? 0;
  RxInt remainingBattleSeconds = 0.obs;
  RxBool isViewVisible = true.obs;
  RxBool isMinViewerTimeout = false.obs;
  bool isJoinSheetOpen = false;
  bool isFrontCamera = true;
  Rx<AppUser?> selectedGiftUser = Rx(null);
  
  List<Gift> get gifts => setting?.gifts ?? [];

  // Properly typed lists to maintain compatibility with existing UI widgets
  RxList<LivestreamUserState> get requestList => <LivestreamUserState>[].obs;
  RxList<LivestreamUserState> get audienceList => <LivestreamUserState>[].obs;
  RxList<LivestreamUserState> get invitedList => <LivestreamUserState>[].obs;
  RxList<LivestreamUserState> get coHostList => <LivestreamUserState>[].obs;
  RxList<LivestreamUserState> get audienceMemberList => <LivestreamUserState>[].obs;
  RxList<StreamView> get streamViews => <StreamView>[].obs;
  RxList<dynamic> get comments => <dynamic>[].obs;
  RxList<LivestreamUserState> get liveUsersStates => <LivestreamUserState>[].obs;
  
  void toggleView() {
    isViewVisible.value = !isViewVisible.value;
  }
}

class StreamView {
  String streamId;
  int streamViewId;
  Widget streamView;
  bool isMuted;

  StreamView(this.streamId, this.streamViewId, this.streamView, this.isMuted);
}

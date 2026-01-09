import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:shortzz/common/controller/firebase_firestore_controller.dart';
import 'package:shortzz/common/extensions/string_extension.dart';
import 'package:shortzz/common/manager/firebase_notification_manager.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/common/service/api/common_service.dart';
import 'package:shortzz/common/service/api/user_service.dart';
import 'package:shortzz/common/service/subscription/subscription_manager.dart';
import 'package:shortzz/common/widget/no_internet_sheet.dart';
import 'package:shortzz/common/widget/restart_widget.dart';
import 'package:shortzz/languages/dynamic_translations.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/common/service/video_preloader_service.dart';
import 'package:shortzz/common/service/network_quality_detector.dart';
import 'package:shortzz/screen/auth_screen/login_screen.dart';
import 'package:shortzz/screen/dashboard_screen/dashboard_screen.dart';
import 'package:shortzz/screen/gif_sheet/gif_sheet_controller.dart';
import 'package:shortzz/utilities/theme_res.dart';

import 'common/service/network_helper/network_helper.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Loggers.success("Handling a background message: ${message.data}");
  await Firebase.initializeApp();
  if (Platform.isIOS) {
    FirebaseNotificationManager.instance.showNotification(message);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Only initialize absolutely critical services synchronously (< 200ms total)
    await GetStorage.init('shortzz'); // Fast local storage - needed for session management
    
    // Load minimal translations for immediate UI
    try {
      Get.put(DynamicTranslations());
    } catch (e) {
      print('Warning: DynamicTranslations initialization deferred: $e');
    }

    // Start the app IMMEDIATELY - heavy initializations will happen in background
    runApp(const RestartWidget(child: MyApp()));
  } catch (e, st) {
    Loggers.error('Fatal crash during app startup $st');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      builder: (context, child) =>
          ScrollConfiguration(behavior: MyBehavior(), child: child!),
      onReady: () {
        // InternetConnectionManager.instance.listenNoInternetConnection();
      },
      translations: Get.isRegistered<DynamicTranslations>() 
          ? Get.find<DynamicTranslations>() 
          : DynamicTranslations(),
      locale: Locale(SessionManager.instance.getLang()),
      fallbackLocale: Locale(SessionManager.instance.getFallbackLang()),
      themeMode: ThemeMode.light,
      darkTheme: ThemeRes.darkTheme(context),
      theme: ThemeRes.lightTheme(context),
      debugShowCheckedModeBanner: false,
      home: DirectAppLauncher(),
    );
  }
}

class DirectAppLauncher extends StatefulWidget {
  @override
  _DirectAppLauncherState createState() => _DirectAppLauncherState();
}

class _DirectAppLauncherState extends State<DirectAppLauncher> {
  @override
  void initState() {
    super.initState();
    // Navigate immediately without any delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateImmediately();
    });
  }

  Future<void> _navigateImmediately() async {
    try {
      // Do minimal Firebase initialization only if absolutely needed
      await Firebase.initializeApp();
      
      // Put essential controllers
      Get.put(GifSheetController());
      Get.put(FirebaseFirestoreController());
      
      // Navigate based on auth status immediately
      if (SessionManager.instance.isLogin()) {
        print('👤 USER LOGGED IN: Navigating to Dashboard');
        // Try to get user details quickly, fallback to login if failed
        final user = await UserService.instance.fetchUserDetails(userId: SessionManager.instance.getUserID());
        if (user != null) {
          Get.off(() => DashboardScreen(myUser: user));
        } else {
          Get.off(() => const LoginScreen());
        }
      } else {
        print('👻 VISITOR MODE: Navigating to Dashboard with overlay');
        Get.off(() => DashboardScreen(myUser: null));
      }
      
      // Initialize remaining services in background after navigation
      _initializeBackgroundServices();
      
    } catch (e) {
      // If anything fails, just go to login
      print('Error during launch: $e');
      Get.off(() => const LoginScreen());
    }
  }

  void _initializeBackgroundServices() async {
    // These run in background and don't block user experience
    try {
      await MobileAds.instance.initialize();
      await FlutterBranchSdk.init();
      await SubscriptionManager.shared.initPlatformState();
      NetworkHelper().initialize();
      Stripe.publishableKey = "pk_live_51R6K6nFYVvjCZloTmfip8fVC8m9xdrNL7bVIap6XPlNWNVuHF8EF3Bj8apZHLykwRSgh6bdKRQSQ6NlDmHgiThYi00ICd90BxR";
      print('✅ Background services initialized');
    } catch (e) {
      print('Background service error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show nothing while we navigate
    return Container(
      color: Colors.white,
      child: const Center(
        child: SizedBox.shrink(),
      ),
    );
  }
}

class FastAppInitializer extends StatefulWidget {
  @override
  _FastAppInitializerState createState() => _FastAppInitializerState();
}

class _FastAppInitializerState extends State<FastAppInitializer> {
  late StreamSubscription _subscription;
  bool isOnline = true;

  @override
  void initState() {
    super.initState();
    
    // Navigate immediately to show splash screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAndNavigate();
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  Future<void> _initializeAndNavigate() async {
    try {
      print('🚀 FAST INITIALIZER: Starting initialization...');
      
      // Do minimal critical initialization first
      await _initializeFirebase();
      
      // Initialize critical controllers
      Get.put(GifSheetController());
      Get.put(FirebaseFirestoreController());
      
      // Initialize video preloader service
      VideoPreloaderService.instance;
      NetworkQualityDetector.instance.initialize();

      // Navigate immediately to the main app (no splash screen delay)
      await _performFinalNavigation();

      // Continue with other heavy initializations in the background (after navigation)
      final List<Future> backgroundTasks = [
        _initializeAds(),
        _initializeBranchSDK(),
        _initializeSubscriptionManager(),
        _initializeNetworkHelper(),
        _initializeStripe(),
      ];

      // Let these complete in background - don't block the user
      Future.wait(backgroundTasks).then((_) {
        print('✅ ALL BACKGROUND SERVICES INITIALIZED');
      }).catchError((e) {
        Loggers.error('Background service error: $e');
      });
      
    } catch (e, st) {
      Loggers.error('Error during initialization: $e\n$st');
      // Even if some services fail, still navigate to keep app functional
      await _performFinalNavigation();
    }
  }

  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      
      // Initialize translations after Firebase is ready
      if (!Get.isRegistered<DynamicTranslations>()) {
        Get.put(DynamicTranslations());
      }
      
      print('✅ Firebase initialized');
    } catch (e, st) {
      Loggers.error('Firebase init error: $e\n$st');
    }
  }

  Future<void> _initializeAds() async {
    try {
      await MobileAds.instance.initialize();
      print('✅ Mobile Ads initialized');
    } catch (e, st) {
      Loggers.error('Mobile Ads init error: $e\n$st');
    }
  }

  Future<void> _initializeBranchSDK() async {
    try {
      await FlutterBranchSdk.init();
      print('✅ Branch SDK initialized');
    } catch (e, st) {
      Loggers.error('Branch SDK init error: $e\n$st');
    }
  }

  Future<void> _initializeSubscriptionManager() async {
    try {
      await SubscriptionManager.shared.initPlatformState();
      print('✅ Subscription Manager initialized');
    } catch (e, st) {
      Loggers.error('SubscriptionManager init error: $e\n$st');
    }
  }

  Future<void> _initializeNetworkHelper() async {
    try {
      NetworkHelper().initialize();
      // Set up network monitoring
      _subscription = NetworkHelper().onConnectionChange.listen((status) {
        isOnline = status;
        if (isOnline) {
          if (Get.isDialogOpen == true) {
            Get.back();
          }
        } else {
          Get.to(() => const NoInternetSheet(), transition: Transition.downToUp);
        }
      });
      print('✅ Network Helper initialized');
    } catch (e, st) {
      Loggers.error('NetworkHelper init error: $e\n$st');
    }
  }

  Future<void> _initializeStripe() async {
    try {
      Stripe.publishableKey = "pk_live_51R6K6nFYVvjCZloTmfip8fVC8m9xdrNL7bVIap6XPlNWNVuHF8EF3Bj8apZHLykwRSgh6bdKRQSQ6NlDmHgiThYi00ICd90BxR";
      print('✅ Stripe initialized');
    } catch (e, st) {
      Loggers.error('Stripe init error: $e\n$st');
    }
  }

  Future<void> _performFinalNavigation() async {
    print('🚀 PERFORMING FINAL NAVIGATION...');
    
    // Do settings fetch in background
    await _fastFetchSettings();
    
    // Navigate based on auth status
    if (SessionManager.instance.isLogin()) {
      print('👤 USER LOGGED IN: Fetching user details...');
      final user = await UserService.instance.fetchUserDetails(userId: SessionManager.instance.getUserID());
      if (user != null) {
        print('✅ USER DETAILS FOUND: Navigating to Dashboard');
        Get.off(() => DashboardScreen(myUser: user));
      } else {
        print('❌ USER DETAILS NOT FOUND: Navigating to Login');
        Get.off(() => const LoginScreen());
      }
    } else {
      print('👻 VISITOR MODE: Navigating to Dashboard with overlay');
      // Send visitors to Dashboard so they can see reels with overlay
      Get.off(() => DashboardScreen(myUser: null));
    }
  }

  Future<void> _fastFetchSettings() async {
    // Do settings fetch in background without blocking navigation
    try {
      bool showNavigate = await CommonService.instance.fetchGlobalSettings();
      
      if (showNavigate) {
        final translations = Get.find<DynamicTranslations>();
        var languages = SessionManager.instance.getSettings()?.languages ?? [];
        
        // Start language download in background, don't wait for it
        _downloadLanguagesInBackground(languages, translations);
      }
    } catch (e) {
      // Silent fail - app can work without settings
      Loggers.error('Settings fetch failed: $e');
    }
  }

  void _downloadLanguagesInBackground(List<Language> languages, DynamicTranslations translations) async {
    // Download languages in background without blocking UI
    try {
      List<Language> downloadLanguages = languages.where((element) => element.status == 1).toList();
      var downloadedFiles = await _downloadAndParseLanguages(downloadLanguages);
      translations.addTranslations(downloadedFiles);

      var defaultLang = languages.firstWhereOrNull((element) => element.isDefault == 1);
      if (defaultLang != null) {
        SessionManager.instance.setFallbackLang(defaultLang.code ?? 'en');
      }
    } catch (e) {
      // Silent fail for language download - app can work without it
      Loggers.error('Language download failed: $e');
    }
  }

  Future<Map<String, Map<String, String>>> _downloadAndParseLanguages(
      List<Language> languages) async {
    const int maxConcurrentDownloads = 3;
    final Set<Future<void>> activeDownloads = {};
    final languageData = <String, Map<String, String>>{};

    for (var language in languages) {
      if (language.code != null && language.csvFile != null) {
        final downloadTask = _downloadAndProcessLanguage(language, languageData);
        activeDownloads.add(downloadTask);

        if (activeDownloads.length >= maxConcurrentDownloads) {
          await Future.any(activeDownloads);
          activeDownloads.removeWhere((task) => task == Future.any(activeDownloads));
        }
      }
    }

    await Future.wait(activeDownloads);
    return languageData;
  }

  Future<void> _downloadAndProcessLanguage(
      Language language, Map<String, Map<String, String>> languageData) async {
    try {
      final response = await http.get(Uri.parse(language.csvFile?.addBaseURL() ?? ''));
      if (response.statusCode == 200) {
        final csvContent = utf8.decode(response.bodyBytes);
        final parsedMap = _parseCsvToMap(csvContent);
        languageData[language.code!] = parsedMap;
        Loggers.info('Downloaded and parsed: ${language.code}');
      } else {
        Loggers.error('Failed to download ${language.code}: ${response.statusCode}');
      }
    } catch (e) {
      Loggers.error('Error downloading ${language.code}: $e');
    }
  }

  Map<String, String> _parseCsvToMap(String csvContent) {
    final rows = const CsvToListConverter().convert(csvContent);
    final map = <String, String>{};

    for (var row in rows) {
      if (row.length >= 2) {
        map[row[0].toString()] = row[1].toString();
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    // Show a branded loading screen instead of black screen
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a1a), // Dark but not pure black
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a1a1a),
              Color(0xFF000000),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo/icon with glow effect
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  "🎬",
                  style: TextStyle(fontSize: 50),
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            const Text(
              'Mixillo',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 2,
            ),
            const SizedBox(height: 16),
            Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Keep the old AppInitializer for reference but rename it
class AppInitializer extends StatefulWidget {
  @override
  _AppInitializerState createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  late StreamSubscription _subscription;
  bool isOnline = true;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  void _initializeApp() async {
    Get.put(GifSheetController());
    Get.put(FirebaseFirestoreController());
    
    _subscription = NetworkHelper().onConnectionChange.listen((status) {
      isOnline = status;
      if (isOnline) {
        Get.back();
      } else {
        Get.to(() => const NoInternetSheet(), transition: Transition.downToUp);
      }
    });

    await Future.wait([_fetchSettings()]);
  }

  Future<void> _fetchSettings() async {
    await Future.delayed(const Duration(milliseconds: 500));
    bool showNavigate = await CommonService.instance.fetchGlobalSettings();
    
    if (showNavigate) {
      final translations = Get.find<DynamicTranslations>();
      var languages = SessionManager.instance.getSettings()?.languages ?? [];
      List<Language> downloadLanguages =
          languages.where((element) => element.status == 1).toList();
      var downloadedFiles = await _downloadAndParseLanguages(downloadLanguages);

      translations.addTranslations(downloadedFiles);

      var defaultLang =
          languages.firstWhereOrNull((element) => element.isDefault == 1);

      if (defaultLang != null) {
        SessionManager.instance.setFallbackLang(defaultLang.code ?? 'en');
      }

      RestartWidget.restartApp(Get.context!);
      if (SessionManager.instance.isLogin()) {
        UserService.instance.fetchUserDetails(userId: SessionManager.instance.getUserID()).then((value) {
          if (value != null) {
            // Go to dashboard (reels are the default tab - index 0)
            Get.off(() => DashboardScreen(myUser: value));
          } else {
            Get.off(() => const LoginScreen());
          }
        });
      } else {
        // For non-logged users, go to dashboard with overlay
        Get.off(() => DashboardScreen(myUser: null));
      }
    }
  }

  Future<Map<String, Map<String, String>>> _downloadAndParseLanguages(
      List<Language> languages) async {
    const int maxConcurrentDownloads = 3;
    final Set<Future<void>> activeDownloads = {};
    final languageData = <String, Map<String, String>>{};

    for (var language in languages) {
      if (language.code != null && language.csvFile != null) {
        final downloadTask = _downloadAndProcessLanguage(language, languageData);
        activeDownloads.add(downloadTask);

        if (activeDownloads.length >= maxConcurrentDownloads) {
          await Future.any(activeDownloads);
          activeDownloads.removeWhere((task) => task == Future.any(activeDownloads));
        }
      }
    }

    await Future.wait(activeDownloads);
    return languageData;
  }

  Future<void> _downloadAndProcessLanguage(
      Language language, Map<String, Map<String, String>> languageData) async {
    try {
      final response = await http.get(Uri.parse(language.csvFile?.addBaseURL() ?? ''));
      if (response.statusCode == 200) {
        final csvContent = utf8.decode(response.bodyBytes);
        final parsedMap = _parseCsvToMap(csvContent);
        languageData[language.code!] = parsedMap;
        Loggers.info('Downloaded and parsed: ${language.code}');
      } else {
        Loggers.error('Failed to download ${language.code}: ${response.statusCode}');
      }
    } catch (e) {
      Loggers.error('Error downloading ${language.code}: $e');
    }
  }

  Map<String, String> _parseCsvToMap(String csvContent) {
    final rows = const CsvToListConverter().convert(csvContent);
    final map = <String, String>{};

    for (var row in rows) {
      if (row.length >= 2) {
        map[row[0].toString()] = row[1].toString();
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
    );
  }
}

class MyBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/common/controller/firebase_firestore_controller.dart';
import 'package:shortzz/common/extensions/list_extension.dart';
import 'package:shortzz/common/extensions/user_extension.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:shortzz/common/manager/session_manager.dart';
import 'package:shortzz/model/general/settings_model.dart';
import 'package:shortzz/model/livestream/app_user.dart';
import 'package:shortzz/model/livestream/livestream.dart';
import 'package:shortzz/model/livestream/livestream_user_state.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/screen/live_stream/livestream_screen/audience/live_stream_audience_screen.dart';
import 'package:shortzz/screen/live_stream/livestream_screen/host/livestream_host_screen.dart';
import 'package:shortzz/utilities/firebase_const.dart';

class LiveStreamSearchScreenController extends BaseController {
  FirebaseFirestore db = FirebaseFirestore.instance;
  RxList<Livestream> livestreamList = <Livestream>[].obs;
  RxList<Livestream> livestreamFilterList = <Livestream>[].obs;
  StreamSubscription<QuerySnapshot<Livestream>>? livestreamListListener;

  // Enhanced Features
  RxInt activeTab = 0.obs; // 0 = Trending, 1 = Following
  RxList<Livestream> featuredStreamsList = <Livestream>[].obs;
  RxList<Livestream> followingStreamsList = <Livestream>[].obs;

  // Safe initialization of FirebaseFirestoreController
  FirebaseFirestoreController get firebaseFirestoreController {
    if (!Get.isRegistered<FirebaseFirestoreController>()) {
      Get.put(FirebaseFirestoreController());
    }
    return Get.find<FirebaseFirestoreController>();
  }

  Setting? get setting => SessionManager.instance.getSettings();

  RxList<DummyLive> get dummyLives => (setting?.dummyLives ?? []).obs;

  // Get current user ID for following filter
  String get currentUserId => SessionManager.instance.getUser()?.id?.toString() ?? '';

  @override
  void onReady() {
    super.onReady();
    // Clean up any old orphaned streams first, then fetch current streams
    Future.wait({
      cleanupOrphanedStreams().then((_) => fetchLiveStreams()), 
      addDummyUsers()
    });
  }

  @override
  void onClose() {
    super.onClose();
    livestreamListListener?.cancel();
  }

  Future<void> fetchLiveStreams() async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 100));

    // Using a map for faster access and modification
    final Map<String, Livestream> livestreamMap = {};

    livestreamListListener = db
        .collection(FirebaseConst.liveStreams)
        .withConverter(
          fromFirestore: (snapshot, options) =>
              Livestream.fromJson(snapshot.data()!),
          toFirestore: (Livestream livestream, options) => livestream.toJson(),
        )
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        final Livestream? livestream = change.doc.data();
        String roomId = livestream?.roomID ?? '';
        if (livestream == null || roomId.isEmpty) continue;

        // Add, modify, or remove based on document change type
        switch (change.type) {
          case DocumentChangeType.added:
            livestreamMap[roomId] = livestream;
            break;

          case DocumentChangeType.modified:
            // Update only if the livestream has changed
            livestreamMap[roomId] = livestream;
            break;

          case DocumentChangeType.removed:
            livestreamMap.remove(roomId);
            break;
        }
      }

      // Convert map back to lists
      livestreamList.value = List.from(livestreamMap.values);
      livestreamFilterList.value = List.from(livestreamMap.values);
      livestreamFilterList
          .sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      // // Perform any additional cleanup or transformations
      // removeDummyLive();

      _assignHostUsersToStreams();

      isLoading.value = false; // Hide loader after initial fetch
    });
  }

  void _assignHostUsersToStreams() {
    final userMap = _userMapFromList(firebaseFirestoreController.users);
    for (var stream in livestreamList) {
      stream.hostUser = userMap[stream.hostId];
    }
    
    // Update filtered lists after assigning users
    _updateFilteredList();
  }

  Map<int, AppUser> _userMapFromList(List<AppUser> list) {
    return {
      for (var user in list)
        if (user.userId != null) user.userId!: user,
    };
  }

  void onLiveUserTap(Livestream stream) async {
    User? myUser = SessionManager.instance.getUser();
    
    // Check if this is the user's own stream
    if (stream.hostId == myUser?.id) {
      // User is trying to join their own stream
      Loggers.info('User tapping on their own stream');
      
      // Check if stream still exists in Firebase (might have been cleaned up)
      try {
        final streamDoc = await FirebaseFirestore.instance
            .collection(FirebaseConst.liveStreams)
            .doc(myUser?.id.toString())
            .get();
            
        if (!streamDoc.exists) {
          // Stream was cleaned up, remove from local list and show message
          Loggers.warning('Stream document no longer exists, cleaning up local list');
          
          // Remove from local lists
          livestreamList.removeWhere((s) => s.roomID == stream.roomID);
          livestreamFilterList.removeWhere((s) => s.roomID == stream.roomID);
          
          showSnackBar('This stream has ended and is no longer available');
          return;
        }
        
        // Stream still exists, user can rejoin as host
        Get.to(() => LivestreamHostScreen(isHost: true, livestream: stream));
        
      } catch (e) {
        Loggers.error('Error checking stream status: $e');
        showSnackBar('Unable to join stream. Please try again.');
        return;
      }
    } else {
      // User is joining someone else's stream as audience
      
      // Verify the stream still exists before joining
      try {
        final streamDoc = await FirebaseFirestore.instance
            .collection(FirebaseConst.liveStreams)
            .doc(stream.hostId.toString())
            .get();
            
        if (!streamDoc.exists) {
          // Stream was ended, remove from local list
          Loggers.warning('Target stream no longer exists');
          
          // Remove from local lists
          livestreamList.removeWhere((s) => s.roomID == stream.roomID);
          livestreamFilterList.removeWhere((s) => s.roomID == stream.roomID);
          
          showSnackBar('This stream has ended');
          return;
        }
        
        // Stream exists, join as audience
        Get.to(() => LiveStreamAudienceScreen(isHost: false, livestream: stream));
        
      } catch (e) {
        Loggers.error('Error joining stream: $e');
        showSnackBar('Unable to join stream. Please try again.');
      }
    }
  }

  /// Refresh the live streams list - useful for external calls
  Future<void> refreshLiveStreams() async {
    Loggers.info('🔄 Refreshing live streams list...');
    await fetchLiveStreams();
  }

  /// Clean up any orphaned streams that might be stuck in the database
  /// This is useful for development/testing when streams don't get properly cleaned up
  Future<void> cleanupOrphanedStreams() async {
    try {
      Loggers.info('🧹 Checking for orphaned streams...');
      
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      final maxStreamDuration = 24 * 60 * 60 * 1000; // 24 hours in milliseconds
      
      final querySnapshot = await db
          .collection(FirebaseConst.liveStreams)
          .where('createdAt', isLessThan: currentTime - maxStreamDuration)
          .get();
      
      if (querySnapshot.docs.isNotEmpty) {
        Loggers.info('Found ${querySnapshot.docs.length} old streams to clean up');
        
        final WriteBatch batch = db.batch();
        
        for (final doc in querySnapshot.docs) {
          // Clean up subcollections first
          final usersStateRef = doc.reference.collection(FirebaseConst.userState);
          final commentsRef = doc.reference.collection(FirebaseConst.comments);
          
          final subcollections = await Future.wait([
            usersStateRef.get(),
            commentsRef.get(),
          ]);
          
          // Delete user states
          for (final subDoc in subcollections[0].docs) {
            batch.delete(subDoc.reference);
          }
          
          // Delete comments
          for (final subDoc in subcollections[1].docs) {
            batch.delete(subDoc.reference);
          }
          
          // Delete main document
          batch.delete(doc.reference);
        }
        
        await batch.commit();
        Loggers.success('✅ Cleaned up ${querySnapshot.docs.length} orphaned streams');
      } else {
        Loggers.info('No orphaned streams found');
      }
    } catch (e) {
      Loggers.error('Failed to cleanup orphaned streams: $e');
    }
  }

  onSearchChange(String value) {
    livestreamFilterList.value = livestreamList.search(value, (p0) {
      return p0.hostUser?.username ?? '';
    }, (p1) => p1.description ?? '');
  }

  Future<void> addDummyUsers() async {
    try {
      // Fetch existing livestreams from Firestore
      final livestreamList = await db
          .collection(FirebaseConst.liveStreams)
          .withConverter<Livestream>(
            fromFirestore: (snapshot, _) =>
                Livestream.fromJson(snapshot.data()!),
            toFirestore: (livestream, _) => livestream.toJson(),
          )
          .get();

      // Collect existing stream IDs
      final existingIds = livestreamList.docs.map((doc) => doc.id).toSet();
      List<String?> dummyIds =
          dummyLives.map((element) => element.userId.toString()).toList();

      for (var dummy in dummyLives) {
        final dummyId = dummy.userId;

        // Skip invalid IDs
        if (dummyId == -1) continue;

        final alreadyExists = existingIds.contains('$dummyId');
        if (!alreadyExists && dummy.status == 1) {
          // Create new dummy livestream
          await createLiveStream(dummy);
          Loggers.info('✅ Created dummy livestream: $dummyId');
        } else if (alreadyExists && dummy.status == 0) {
          // Delete if status is inactive
          await deleteStreamOnFirebase(dummyId);
          Loggers.info('🗑️ Deleted inactive dummy livestream: $dummyId');
        } else {
          Loggers.info(
              'ℹ️ No action for: $dummyId (exists: $alreadyExists, status: ${dummy.status})');
        }
      }
      // Delete any extra livestreams in Firestore not present in dummyLives
      final outdatedIds = existingIds
          .difference(dummyIds.toSet()); // Strings in Firestore not in dummy

      for (var id in outdatedIds) {
        if (id.isNotEmpty) {
          await deleteStreamOnFirebase(int.tryParse(id) ?? -1);
          Loggers.info('🗑️ Removed orphaned livestream from Firestore: $id');
        }
      }
    } catch (e, _) {
      Loggers.error('❌ Error in addDummyUsers: $e');
    }
  }

  Future<void> createLiveStream(DummyLive? dummyLive) async {
    User? dummyUser = dummyLive?.user;
    if (dummyUser == null) {
      Loggers.error('Dummy User Not found');
      return;
    }
    int userId = dummyLive?.userId ?? -1;

    DocumentReference livestreamRef =
        db.collection(FirebaseConst.liveStreams).doc('$userId');

    int time = DateTime.now().millisecondsSinceEpoch;

    // Livestream model
    Livestream livestream = dummyUser.livestream(
        type: LivestreamType.dummy,
        time: time,
        dummyUserLink: dummyLive?.link,
        isDummyLive: 1,
        description: dummyLive?.title);

    // LivestreamUser model
    AppUser? livestreamUser = dummyUser.appUser;

    // LivestreamUserState model
    LivestreamUserState livestreamUserState =
        dummyUser.streamState(time: time, stateType: LivestreamUserType.host);

    try {
      DocumentReference usersRef =
          db.collection(FirebaseConst.appUsers).doc('$userId');
      DocumentReference userStateRef =
          livestreamRef.collection(FirebaseConst.userState).doc('$userId');

      WriteBatch batch = db.batch();

      bool isExist = (await livestreamRef.get()).exists;
      bool isUserExist = (await usersRef.get()).exists;

      if (isExist) {
        // Update existing documents
        batch.update(livestreamRef, livestream.toJson());
        batch.update(userStateRef, livestreamUserState.toJson());
      } else {
        // Create new documents
        batch.set(livestreamRef, livestream.toJson());
        batch.set(userStateRef, livestreamUserState.toJson());
      }
      if (isUserExist) {
        batch.update(usersRef, livestreamUser.toJson());
      } else {
        batch.set(usersRef, livestreamUser.toJson());
      }

      await batch.commit();
      Loggers.success(isExist ? 'Updated Dummy Live' : 'Created Dummy Live');
    } catch (e, stackTrace) {
      Loggers.error('Failed to create/update live stream: $e');
      Loggers.error('StackTrace: $stackTrace');
    }
  }

  Future<void> deleteStreamOnFirebase(int? dummyUserId) async {
    if (dummyUserId == null) return;

    final String roomId = dummyUserId.toString();

    final DocumentReference livestreamRef =
        db.collection(FirebaseConst.liveStreams).doc(roomId);

    final CollectionReference usersStateRef =
        livestreamRef.collection(FirebaseConst.userState);

    final CollectionReference commentsRef =
        livestreamRef.collection(FirebaseConst.comments);

    try {
      // Fetch both collections in parallel
      final results = await Future.wait([
        usersStateRef.get(),
        commentsRef.get(),
      ]);

      final QuerySnapshot usersSnapshot = results[0];
      final QuerySnapshot commentsSnapshot = results[1];

      final WriteBatch batch = db.batch();

      // Queue deletions for user states
      for (final doc in usersSnapshot.docs) {
        batch.delete(doc.reference);
      }
      Loggers.info('Queued ${usersSnapshot.size} user state deletions.');

      // Queue deletions for comments
      for (final doc in commentsSnapshot.docs) {
        batch.delete(doc.reference);
      }
      Loggers.info('Queued ${commentsSnapshot.size} comment deletions.');

      // Delete the livestream document
      batch.delete(livestreamRef);

      // Commit all deletions in one batch
      await batch.commit();
      Loggers.success(
          'Deleted live stream, user states, and comments from Firestore.');
    } catch (e, stackTrace) {
      Loggers.error('Failed to delete live stream: $e');
      Loggers.error('StackTrace: $stackTrace');
    }
  }

  void removeDummyLive() {
    final dummyStream =
        livestreamFilterList.where((e) => e.isDummyLive == 1).toList();
    if (dummyStream.isEmpty) return;
    if (setting?.liveDummyShow == 0) {
      for (var element in dummyStream) {
        deleteStreamOnFirebase(element.hostId);
      }
    } else {
      for (var element in dummyStream) {
        final shouldDelete = dummyLives.isEmpty ||
            !dummyLives.any((e) => e.userId == element.hostId);

        if (shouldDelete) {
          deleteStreamOnFirebase(element.hostId);
        }
      }
    }
  }

  /// Enhanced Features Methods

  /// Set active tab (0 = Trending, 1 = Following)
  void setActiveTab(int tabIndex) {
    activeTab.value = tabIndex;
    _updateFilteredList();
  }

  /// Update filtered list based on active tab
  void _updateFilteredList() {
    if (activeTab.value == 0) {
      // Trending - show all streams sorted by viewer count and creation time
      livestreamFilterList.value = List.from(livestreamList)
        ..sort((a, b) {
          // Sort by viewer count first, then by creation time
          int viewerComparison = (b.watchingCount ?? 0).compareTo(a.watchingCount ?? 0);
          if (viewerComparison != 0) return viewerComparison;
          return (b.createdAt ?? 0).compareTo(a.createdAt ?? 0);
        });
    } else {
      // Following - show only streams from users the current user follows
      _updateFollowingStreams();
    }
    _updateFeaturedStreams();
  }

  /// Update following streams list
  void _updateFollowingStreams() {
    // Get current user's following list
    final currentUser = SessionManager.instance.getUser();
    final followingIds = currentUser?.followingIds ?? [];
    
    followingStreamsList.value = livestreamList
        .where((stream) => followingIds.contains(stream.hostId))
        .toList()
      ..sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
    
    livestreamFilterList.value = List.from(followingStreamsList);
  }

  /// Update featured streams - these could be manually selected by admin
  /// For now, we'll select top streams by viewer count as featured
  void _updateFeaturedStreams() {
    // Get top 10 streams by viewer count as featured
    // In real implementation, these IDs would come from admin settings
    final topStreams = List<Livestream>.from(livestreamList)
      ..sort((a, b) => (b.watchingCount ?? 0).compareTo(a.watchingCount ?? 0));
    
    featuredStreamsList.value = topStreams.take(10).toList();
  }
}

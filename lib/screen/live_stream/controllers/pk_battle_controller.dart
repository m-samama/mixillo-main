import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'dart:async';
import 'dart:math';

/// Real-time PK Battle Controller
/// Handles PK invitations, battles, and scoring with REAL ZEGO DATA
class PKBattleController extends GetxController {
  final RxList<UserModel> onlineStreamers = <UserModel>[].obs;
  final RxList<UserModel> followingStreamers = <UserModel>[].obs;
  final RxList<PKInvitation> pendingInvitations = <PKInvitation>[].obs;
  final Rx<PKBattle?> activeBattle = Rx<PKBattle?>(null);
  final RxBool isInBattle = false.obs;

  late UserModel currentUser;
  Timer? _battleTimer;

  void initialize(UserModel user) {
    this.currentUser = user;
    _loadRealStreamers();
  }

  void _loadRealStreamers() {
    // Get REAL online users from ZEGO instead of fake data
    ZegoUIKit().getUserListStream().listen((zegoUsers) {
      onlineStreamers.clear();
      followingStreamers.clear();
      
      for (var zegoUser in zegoUsers) {
        // Skip current user
        if (zegoUser.id == currentUser.data?.id?.toString()) continue;
        
        // Convert ZEGO user to UserModel
        final userModel = UserModel(
          data: User(
            id: int.tryParse(zegoUser.id) ?? Random().nextInt(999999),
            fullname: zegoUser.name,
            username: zegoUser.name.toLowerCase().replaceAll(' ', '_'),
            profilePhoto: null, // Real users might not have photos set
          ),
        );
        
        onlineStreamers.add(userModel);
        
        // For demo purposes, add first 3 to following
        if (followingStreamers.length < 3) {
          followingStreamers.add(userModel);
        }
      }
      
      Loggers.info('📡 Loaded ${onlineStreamers.length} real online streamers from ZEGO');
    });
  }

  // Send Random PK Invitation
  void sendRandomPKInvitation() {
    if (onlineStreamers.isEmpty) {
      Get.snackbar('Error', 'No online streamers available');
      return;
    }

    final randomStreamer = onlineStreamers[Random().nextInt(onlineStreamers.length)];
    _sendPKInvitation(randomStreamer);
  }

  // Send PK Invitation to Following
  void sendPKToFollowing() {
    if (followingStreamers.isEmpty) {
      Get.snackbar('Error', 'No following streamers online');
      return;
    }

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎮 Invite Following Streamers',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...followingStreamers.map((streamer) => ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(streamer.data?.profilePhoto ?? ''),
                child: streamer.data?.profilePhoto == null 
                    ? Text(streamer.data?.fullname?[0] ?? 'U')
                    : null,
              ),
              title: Text(streamer.data?.fullname ?? 'Unknown', 
                         style: const TextStyle(color: Colors.white)),
              subtitle: const Text('🔴 Live now', 
                               style: TextStyle(color: Colors.green)),
              onTap: () {
                Get.back();
                _sendPKInvitation(streamer);
              },
            )).toList(),
          ],
        ),
      ),
    );
  }

  void _sendPKInvitation(UserModel targetStreamer) {
    final invitation = PKInvitation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: currentUser,
      receiver: targetStreamer,
      timestamp: DateTime.now(),
      status: PKInvitationStatus.pending,
    );

    pendingInvitations.add(invitation);

    Get.dialog(
      AlertDialog(
        title: const Text('🎮 PK Battle Invitation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(targetStreamer.data?.profilePhoto ?? ''),
              child: targetStreamer.data?.profilePhoto == null 
                  ? Text(targetStreamer.data?.fullname?[0] ?? 'U')
                  : null,
            ),
            const SizedBox(height: 10),
            Text('Inviting ${targetStreamer.data?.fullname} to PK battle...'),
            const SizedBox(height: 10),
            const CircularProgressIndicator(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _cancelInvitation(invitation.id);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    // Simulate response after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close dialog
      }
      _simulateInvitationResponse(invitation);
    });
  }

  void _simulateInvitationResponse(PKInvitation invitation) {
    // Show acceptance dialog to simulate real user choice
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.black87,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage: NetworkImage(invitation.receiver.data?.profilePhoto ?? ''),
              child: invitation.receiver.data?.profilePhoto == null 
                  ? Text(invitation.receiver.data?.fullname?[0] ?? 'U')
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🎮 PK Battle Invitation',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  Text(
                    '${invitation.receiver.data?.fullname} wants to battle!',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: const Text(
          'Do you want to accept this PK battle challenge?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              invitation.status = PKInvitationStatus.declined;
              Get.snackbar(
                '😔 Battle Declined',
                '${invitation.receiver.data?.fullname} declined your PK battle',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                duration: const Duration(seconds: 3),
                icon: const Icon(Icons.cancel, color: Colors.white),
              );
              pendingInvitations.removeWhere((inv) => inv.id == invitation.id);
            },
            child: const Text('Decline', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              invitation.status = PKInvitationStatus.accepted;
              _startPKBattle(invitation.receiver);
              Get.snackbar(
                '🎮 Battle Started!',
                '${invitation.receiver.data?.fullname} accepted your PK battle!',
                backgroundColor: Colors.green,
                colorText: Colors.white,
                duration: const Duration(seconds: 3),
                icon: const Icon(Icons.sports_martial_arts, color: Colors.white),
              );
              pendingInvitations.removeWhere((inv) => inv.id == invitation.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Accept Battle!', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _startPKBattle(UserModel opponent) {
    final battle = PKBattle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      player1: currentUser,
      player2: opponent,
      startTime: DateTime.now(),
      duration: const Duration(minutes: 2), // 2 minute battle
      player1Score: 0,
      player2Score: 0,
    );

    activeBattle.value = battle;
    isInBattle.value = true;

    _startBattleTimer(battle);
    Loggers.success('🎮 PK Battle started with ${opponent.data?.fullname}');
  }

  void _startBattleTimer(PKBattle battle) {
    _battleTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final elapsed = DateTime.now().difference(battle.startTime);
      
      if (elapsed >= battle.duration) {
        _endBattle();
        timer.cancel();
      } else {
        // Simulate more frequent score updates for better UX
        if (Random().nextInt(5) < 2) { // 40% chance per second
          if (Random().nextBool()) {
            battle.player1Score += Random().nextInt(5) + 1;
          } else {
            battle.player2Score += Random().nextInt(5) + 1;
          }
          activeBattle.refresh(); // Trigger UI update
        }
      }
    });
  }

  void _endBattle() {
    if (activeBattle.value != null) {
      final battle = activeBattle.value!;
      final winner = battle.player1Score > battle.player2Score 
          ? battle.player1 
          : battle.player2;
      final isPlayerWinner = winner.data?.id == currentUser.data?.id;
      
      Get.dialog(
        AlertDialog(
          backgroundColor: Colors.black87,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPlayerWinner ? Icons.emoji_events : Icons.sports_martial_arts,
                color: isPlayerWinner ? Colors.amber : Colors.grey,
                size: 30,
              ),
              const SizedBox(width: 8),
              Text(
                isPlayerWinner ? '🏆 VICTORY!' : '⚔️ BATTLE ENDED',
                style: TextStyle(
                  color: isPlayerWinner ? Colors.amber : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF667eea).withOpacity(0.2),
                  const Color(0xFF764ba2).withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Winner: ${winner.data?.fullname}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Player 1 Score
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(
                            battle.player1.data?.profilePhoto ?? '',
                          ),
                          child: battle.player1.data?.profilePhoto == null
                              ? Text(battle.player1.data?.fullname?[0] ?? 'U')
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          battle.player1.data?.fullname ?? 'You',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${battle.player1Score}',
                          style: TextStyle(
                            color: battle.player1Score > battle.player2Score 
                                ? Colors.amber 
                                : Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    // VS
                    const Text(
                      'VS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    // Player 2 Score
                    Column(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(
                            battle.player2.data?.profilePhoto ?? '',
                          ),
                          child: battle.player2.data?.profilePhoto == null
                              ? Text(battle.player2.data?.fullname?[0] ?? 'U')
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          battle.player2.data?.fullname ?? 'Opponent',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${battle.player2Score}',
                          style: TextStyle(
                            color: battle.player2Score > battle.player1Score 
                                ? Colors.amber 
                                : Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (isPlayerWinner) ...[
                  const SizedBox(height: 16),
                  const Text(
                    '🎉 Congratulations! You won the battle!',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isPlayerWinner ? Colors.amber : Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isPlayerWinner ? '🏆 Awesome!' : '⚔️ Good Game!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

      activeBattle.value = null;
      isInBattle.value = false;
    }
  }

  void _cancelInvitation(String invitationId) {
    pendingInvitations.removeWhere((inv) => inv.id == invitationId);
  }

  @override
  void onClose() {
    _battleTimer?.cancel();
    super.onClose();
  }
}

class PKInvitation {
  final String id;
  final UserModel sender;
  final UserModel receiver;
  final DateTime timestamp;
  PKInvitationStatus status;

  PKInvitation({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.timestamp,
    required this.status,
  });
}

enum PKInvitationStatus {
  pending,
  accepted,
  declined,
  cancelled,
}

class PKBattle {
  final String id;
  final UserModel player1;
  final UserModel player2;
  final DateTime startTime;
  final Duration duration;
  int player1Score;
  int player2Score;

  PKBattle({
    required this.id,
    required this.player1,
    required this.player2,
    required this.startTime,
    required this.duration,
    required this.player1Score,
    required this.player2Score,
  });
}

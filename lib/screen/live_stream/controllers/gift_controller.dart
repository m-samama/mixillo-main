import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shortzz/model/user_model/user_model.dart';
import 'package:shortzz/common/manager/logger.dart';
import 'dart:async';

/// Real-time Gift Controller with TikTok-style animations
class GiftController extends GetxController with GetTickerProviderStateMixin {
  final RxList<Gift> availableGifts = <Gift>[].obs;
  final RxList<GiftAnimation> activeAnimations = <GiftAnimation>[].obs;
  final RxInt totalGiftsReceived = 0.obs;
  final RxInt totalCoinsReceived = 0.obs;
  final RxList<ReceivedGift> recentGifts = <ReceivedGift>[].obs;

  late UserModel currentUser;
  late bool isHost;

  @override
  void onInit() {
    super.onInit();
    _initializeGifts();
  }

  void initialize(UserModel user, bool isHost) {
    this.currentUser = user;
    this.isHost = isHost;
  }

  void _initializeGifts() {
    availableGifts.addAll([
      Gift(id: '1', name: 'Rose', emoji: '🌹', coinValue: 10, color: Colors.red),
      Gift(id: '2', name: 'Heart', emoji: '❤️', coinValue: 20, color: Colors.pink),
      Gift(id: '3', name: 'Diamond', emoji: '💎', coinValue: 100, color: Colors.blue),
      Gift(id: '4', name: 'Crown', emoji: '👑', coinValue: 500, color: Colors.yellow),
      Gift(id: '5', name: 'Rocket', emoji: '🚀', coinValue: 1000, color: Colors.orange),
      Gift(id: '6', name: 'Castle', emoji: '🏰', coinValue: 5000, color: Colors.purple),
    ]);
  }

  // Send Gift with TikTok-style animation
  void sendGift(Gift gift, UserModel recipient) {
    // Create animation
    final animation = GiftAnimation(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      gift: gift,
      sender: currentUser,
      recipient: recipient,
      startTime: DateTime.now(),
    );

    activeAnimations.add(animation);
    
    // Remove animation after 3 seconds
    Timer(const Duration(seconds: 3), () {
      activeAnimations.removeWhere((anim) => anim.id == animation.id);
    });

    // If recipient is host, add to their received gifts
    if (recipient.data?.id == currentUser.data?.id || isHost) {
      final receivedGift = ReceivedGift(
        gift: gift,
        sender: currentUser,
        timestamp: DateTime.now(),
        quantity: 1,
      );
      
      recentGifts.insert(0, receivedGift);
      totalGiftsReceived.value += 1;
      totalCoinsReceived.value += gift.coinValue;
      
      // Keep only last 50 gifts
      if (recentGifts.length > 50) {
        recentGifts.removeRange(50, recentGifts.length);
      }
    }

    Get.snackbar(
      '🎁',
      '${currentUser.data?.fullname} sent ${gift.emoji} ${gift.name}!',
      backgroundColor: gift.color.withOpacity(0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );

    Loggers.success('🎁 Gift sent: ${gift.name} to ${recipient.data?.fullname}');
  }

  // Get total coins earned today
  int getTodayCoins() {
    final today = DateTime.now();
    return recentGifts
        .where((gift) => 
            gift.timestamp.day == today.day &&
            gift.timestamp.month == today.month &&
            gift.timestamp.year == today.year)
        .fold(0, (sum, gift) => sum + (gift.gift.coinValue * gift.quantity));
  }

  // Get gifts from specific sender
  List<ReceivedGift> getGiftsFromSender(String senderId) {
    return recentGifts.where((gift) => gift.sender.data?.id == senderId).toList();
  }
}

class Gift {
  final String id;
  final String name;
  final String emoji;
  final int coinValue;
  final Color color;

  Gift({
    required this.id,
    required this.name,
    required this.emoji,
    required this.coinValue,
    required this.color,
  });
}

class GiftAnimation {
  final String id;
  final Gift gift;
  final UserModel sender;
  final UserModel recipient;
  final DateTime startTime;

  GiftAnimation({
    required this.id,
    required this.gift,
    required this.sender,
    required this.recipient,
    required this.startTime,
  });
}

class ReceivedGift {
  final Gift gift;
  final UserModel sender;
  final DateTime timestamp;
  final int quantity;

  ReceivedGift({
    required this.gift,
    required this.sender,
    required this.timestamp,
    required this.quantity,
  });
}

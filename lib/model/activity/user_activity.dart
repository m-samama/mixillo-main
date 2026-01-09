class UserActivity {
  final String? id;
  final String? type; // 'like', 'comment', 'save', 'follow', 'share'
  final String? userId; // Who performed the action
  final String? userName;
  final String? userImage;
  final String? targetId; // Post/Product ID that was interacted with
  final String? targetType; // 'post', 'reel', 'product'
  final String? targetImage; // Thumbnail of the content
  final String? message; // Description of the activity
  final DateTime? createdAt;
  final bool? isRead;

  UserActivity({
    this.id,
    this.type,
    this.userId,
    this.userName,
    this.userImage,
    this.targetId,
    this.targetType,
    this.targetImage,
    this.message,
    this.createdAt,
    this.isRead,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id']?.toString(),
      type: json['type']?.toString(),
      userId: json['user_id']?.toString(),
      userName: json['user_name']?.toString(),
      userImage: json['user_image']?.toString(),
      targetId: json['target_id']?.toString(),
      targetType: json['target_type']?.toString(),
      targetImage: json['target_image']?.toString(),
      message: json['message']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      isRead: json['is_read'] == 1 || json['is_read'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'user_id': userId,
      'user_name': userName,
      'user_image': userImage,
      'target_id': targetId,
      'target_type': targetType,
      'target_image': targetImage,
      'message': message,
      'created_at': createdAt?.toIso8601String(),
      'is_read': isRead == true ? 1 : 0,
    };
  }

  String getActivityMessage() {
    switch (type) {
      case 'like':
        return '$userName liked your ${targetType ?? 'content'}';
      case 'comment':
        return '$userName commented on your ${targetType ?? 'content'}';
      case 'save':
        return '$userName saved your ${targetType ?? 'content'}';
      case 'follow':
        return '$userName started following you';
      case 'share':
        return '$userName shared your ${targetType ?? 'content'}';
      default:
        return message ?? '$userName interacted with your content';
    }
  }

  String getTimeAgo() {
    if (createdAt == null) return '';
    
    final now = DateTime.now();
    final difference = now.difference(createdAt!);
    
    if (difference.inDays > 7) {
      return '${createdAt!.day}/${createdAt!.month}/${createdAt!.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}

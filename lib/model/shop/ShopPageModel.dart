class ShopPageModel {
  List<Products>? products;
  List<User>? users;

  ShopPageModel({this.products, this.users});

  ShopPageModel.fromJson(Map<String, dynamic> json) {
    if (json['products'] != null) {
      products = <Products>[];
      json['products'].forEach((v) {
        products!.add(Products.fromJson(v));
      });
    }
    if (json['users'] != null) {
      users = <User>[];
      json['users'].forEach((v) {
        users!.add(User.fromJson(v));
      });
    }
  }
}

class Products {
  int? id;
  int? userId;
  String? name;
  String? type;
  String? description;
  List<String>? images;
  int? price;
  int? discountedPrices;
  int? quantity;
  String? shippingDays;
  List<Variations>? variations;
  String? createdAt;
  String? updatedAt;
  User? user;

  Products({this.id, this.userId, this.name, this.type, this.description, this.images, this.price, this.discountedPrices, this.quantity, this.shippingDays, this.variations, this.createdAt, this.updatedAt, this.user});

  Products.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    name = json['name'];
    type = json['type'];
    description = json['description'];
    images = json['images'].cast<String>();
    price = json['price'];
    discountedPrices = json['discounted_prices'];
    quantity = json['quantity'];
    shippingDays = json['shipping_days'];
    if (json['variations'] != null) {
      variations = <Variations>[];
      json['variations'].forEach((v) {
        variations!.add(Variations.fromJson(v));
      });
    }
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
  }
}

class Variations {
  String? name;
  int? price;
  int? discountedPrice;
  int? quantity;

  Variations({this.name, this.price, this.discountedPrice, this.quantity});

  Variations.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    price = json['price'];
    discountedPrice = json['discountedPrice'];
    quantity = json['quantity'];
  }
}

class User {
  int? id;
  int? isDummy;
  String? identity;
  String? fullname;
  String? username;
  String? userEmail;
  int? mobileCountryCode;
  String? userMobileNo;
  String? profilePhoto;
  String? loginMethod;
  int? device;
  String? deviceToken;
  int? notifyPostLike;
  int? notifyPostComment;
  int? notifyFollow;
  int? notifyMention;
  int? notifyGiftReceived;
  int? notifyChat;
  int? isVerify;
  int? whoCanViewPost;
  int? showMyFollowing;
  int? receiveMessage;
  int? coinWallet;
  int? coinCollectedLifetime;
  int? coinGiftedLifetime;
  int? coinPurchasedLifetime;
  String? bio;
  int? followerCount;
  int? followingCount;
  int? totalPostLikesCount;
  int? isFreez;
  String? country;
  String? countryCode;
  String? region;
  String? regionName;
  String? city;
  double? lat;
  double? lon;
  String? timezone;
  String? appLastUsedAt;
  String? savedMusicIds;
  int? isModerator;
  String? appLanguage;

  User({
    this.id,
    this.isDummy,
    this.identity,
    this.fullname,
    this.username,
    this.userEmail,
    this.mobileCountryCode,
    this.userMobileNo,
    this.profilePhoto,
    this.loginMethod,
    this.device,
    this.deviceToken,
    this.notifyPostLike,
    this.notifyPostComment,
    this.notifyFollow,
    this.notifyMention,
    this.notifyGiftReceived,
    this.notifyChat,
    this.isVerify,
    this.whoCanViewPost,
    this.showMyFollowing,
    this.receiveMessage,
    this.coinWallet,
    this.coinCollectedLifetime,
    this.coinGiftedLifetime,
    this.coinPurchasedLifetime,
    this.bio,
    this.followerCount,
    this.followingCount,
    this.totalPostLikesCount,
    this.isFreez,
    this.country,
    this.countryCode,
    this.region,
    this.regionName,
    this.city,
    this.lat,
    this.lon,
    this.timezone,
    this.appLastUsedAt,
    this.savedMusicIds,
    this.isModerator,
    this.appLanguage,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    isDummy = json['is_dummy'];
    identity = json['identity'];
    fullname = json['fullname'];
    username = json['username'];
    userEmail = json['user_email'];
    mobileCountryCode = json['mobile_country_code'];
    userMobileNo = json['user_mobile_no'] ?? "";
    profilePhoto = json['profile_photo'];
    loginMethod = json['login_method'];
    device = json['device'];
    deviceToken = json['device_token'];
    notifyPostLike = json['notify_post_like'];
    notifyPostComment = json['notify_post_comment'];
    notifyFollow = json['notify_follow'];
    notifyMention = json['notify_mention'];
    notifyGiftReceived = json['notify_gift_received'];
    notifyChat = json['notify_chat'];
    isVerify = json['is_verify'];
    whoCanViewPost = json['who_can_view_post'];
    showMyFollowing = json['show_my_following'];
    receiveMessage = json['receive_message'];
    coinWallet = json['coin_wallet'];
    coinCollectedLifetime = json['coin_collected_lifetime'];
    coinGiftedLifetime = json['coin_gifted_lifetime'];
    coinPurchasedLifetime = json['coin_purchased_lifetime'];
    bio = json['bio'];
    followerCount = json['follower_count'];
    followingCount = json['following_count'];
    totalPostLikesCount = json['total_post_likes_count'];
    isFreez = json['is_freez'];
    country = json['country'];
    countryCode = json['countryCode'];
    region = json['region'];
    regionName = json['regionName'];
    city = json['city'];
    lat = json['lat'];
    lon = json['lon'];
    timezone = json['timezone'];
    appLastUsedAt = json['app_last_used_at'];
    savedMusicIds = json['saved_music_ids'];
    isModerator = json['is_moderator'];
    appLanguage = json['app_language'];
  }
}

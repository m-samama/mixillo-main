class CartModel {
  List<Cart>? cart;

  CartModel({this.cart});

  CartModel.fromJson(Map<String, dynamic> json) {
    if (json['cart'] != null) {
      cart = <Cart>[];
      json['cart'].forEach((v) {
        cart!.add(Cart.fromJson(v));
      });
    }
  }
}

class Cart {
  int? id;
  int? userId;
  int? productId;
  int quantity = 0;
  int? variation;
  String? createdAt;
  String? updatedAt;
  Product? product;

  Cart({this.id, this.userId, this.productId, required this.quantity, this.variation, this.createdAt, this.updatedAt, this.product});

  Cart.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    productId = json['product_id'];
    quantity = json['quantity'];
    variation = json['variation'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    product = json['product'] != null ? Product.fromJson(json['product']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['product_id'] = productId;
    data['quantity'] = quantity;
    data['variation'] = variation;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (product != null) {
      data['product'] = product!.toJson();
    }
    return data;
  }
}

class Product {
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

  Product({this.id, this.userId, this.name, this.type, this.description, this.images, this.price, this.discountedPrices, this.quantity, this.shippingDays, this.variations, this.createdAt, this.updatedAt});

  Product.fromJson(Map<String, dynamic> json) {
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
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_id'] = userId;
    data['name'] = name;
    data['type'] = type;
    data['description'] = description;
    data['images'] = images;
    data['price'] = price;
    data['discounted_prices'] = discountedPrices;
    data['quantity'] = quantity;
    data['shipping_days'] = shippingDays;
    if (variations != null) {
      data['variations'] = variations!.map((v) => v.toJson()).toList();
    }
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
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

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['price'] = price;
    data['discountedPrice'] = discountedPrice;
    data['quantity'] = quantity;
    return data;
  }
}
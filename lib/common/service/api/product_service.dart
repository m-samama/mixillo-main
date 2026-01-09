import 'package:shortzz/common/service/api/api_service.dart';
import 'package:shortzz/common/service/utils/web_service.dart';

import '../../../model/shop/AddressModel.dart';
import '../../../model/shop/CartModel.dart';
import '../../../model/shop/ShopPageModel.dart';

class ProductService {
  ProductService._();

  static final ProductService instance = ProductService._();

  Future addProduct({String? productType, String? name, String? description, String? images, String? price, String? discountedPrice, String? quantity, String? shippingDays, String? variations}) async {
    await ApiService.instance.call(url: WebService.product.addProduct, param: {"productType": productType, "name": name, "description": description, "images": images, "price": price, "discountedPrice": discountedPrice, "quantity": quantity, "shippingDays": shippingDays, "variations": variations});
    return null;
  }

  /// Fetch current user's products using MyProduct API with GET method
  Future<ShopPageModel?> fetchMyProducts() async {
    ShopPageModel response = await ApiService.instance.callGet(
      url: WebService.product.myProducts, 
      fromJson: ShopPageModel.fromJson
    );
    return response;
  }

  /// Fetch specific user's products (for viewing other users' shops)
  Future<ShopPageModel?> fetchUserProducts({int? userId}) async {
    ShopPageModel response = await ApiService.instance.call(
      url: WebService.product.getUserProducts, 
      fromJson: ShopPageModel.fromJson, 
      param: {"userId": userId.toString()}
    );
    return response;
  }

  /// Update product using correct API endpoint and parameters
  Future updateProduct({
    required int productId, 
    String? productType, 
    String? name, 
    String? description, 
    String? images, 
    String? price, 
    String? discountedPrice, 
    String? quantity, 
    String? shippingDays, 
    String? variations, 
    String? status
  }) async {
    await ApiService.instance.call(
      url: WebService.product.updateProduct, 
      param: {
        "id": productId.toString(), // Using 'id' as specified in your API
        if (productType != null) "productType": productType,
        if (name != null) "name": name,
        if (description != null) "description": description,
        if (images != null) "images": images,
        if (price != null) "price": price,
        if (discountedPrice != null) "discountedPrice": discountedPrice,
        if (quantity != null) "quantity": quantity,
        if (shippingDays != null) "shippingDays": shippingDays,
        if (variations != null) "variations": variations,
        if (status != null) "status": status,
      }
    );
  }

  /// Delete product using correct API endpoint and parameters
  Future deleteProduct({required int productId}) async {
    await ApiService.instance.call(
      url: WebService.product.deleteProduct, 
      param: {"id": productId.toString()} // Using 'id' as specified in your API
    );
  }

  Future markProductAsSoldOut({required int productId}) async {
    await ApiService.instance.call(
      url: WebService.product.markAsSoldOut, 
      param: {"id": productId.toString()}
    );
  }

  Future markProductAsInStock({required int productId, required int quantity}) async {
    await ApiService.instance.call(
      url: WebService.product.markAsInStock, 
      param: {
        "id": productId.toString(), 
        "quantity": quantity.toString()
      }
    );
  }

  Future<ShopPageModel?> fetchShopPageData(int? userID) async {
    ShopPageModel response = await ApiService.instance.call(url: WebService.product.getShop, fromJson: ShopPageModel.fromJson, param: {"userID": userID.toString()});
    return response;
  }

  Future<CartModel?> fetchCart() async {
    CartModel response = await ApiService.instance.call(url: WebService.product.getCart, fromJson: CartModel.fromJson);
    return response;
  }

  Future<void> addToCart(id, quantity, variation) async {
    await ApiService.instance.call(url: WebService.product.addToCart, param: {"id": id, "quantity": quantity, "variation": variation});
    return;
  }

  Future<void> deleteFromCart(id, quantity, variation) async {
    await ApiService.instance.call(url: WebService.product.deleteFromCart, param: {"id": id, "quantity": quantity, "variation": variation});
    return;
  }

  Future<AddressModel?> getAllAddress() async {
    AddressModel response = await ApiService.instance.call(url: WebService.product.getAddress, fromJson: AddressModel.fromJson);
    return response;
  }

  Future<AddressModel?> saveAddress(data) async {
    AddressModel response = await ApiService.instance.call(url: WebService.product.saveAddress, param: data);
    return response;
  }

  Future<dynamic> getStripeOrder() async {
    var response = await ApiService.instance.call(url: WebService.product.stripeOrder, param: {});
    return response;
  }
}

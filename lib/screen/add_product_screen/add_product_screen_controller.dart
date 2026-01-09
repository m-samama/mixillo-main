import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';

import '../../common/controller/base_controller.dart';
import '../../common/service/api/common_service.dart';
import '../../common/service/api/product_service.dart';

enum ProductType { normal, variation }

class ProductVariation {
  String name;
  double? price;
  double? discountedPrice;
  int? quantity;

  ProductVariation({required this.name, this.price, this.discountedPrice, this.quantity});

  Map<String, dynamic> toJson() => {'name': name, 'price': price, 'discountedPrice': discountedPrice, 'quantity': quantity};
}

class AddProductScreenController extends BaseController {
  // Step tracking
  int currentStep = 0;

  bool loading = false;

  // Product type
  ProductType? productType;

  // Basic info
  String name = '';
  String description = '';
  List<String> images = [];

  // Normal product fields
  double? price;
  double? discountedPrice;
  int? quantity;

  // Variation product fields
  List<ProductVariation> variations = [];

  // Shipping
  String? shippingDays;

  // Validation methods
  bool validateStep(int step) {
    switch (step) {
      case 0:
        return productType != null && name.isNotEmpty && description.isNotEmpty && images.isNotEmpty;
      case 1:
        if (productType == ProductType.normal) {
          return price != null && price! > 0 && quantity != null && quantity! > 0;
        } else {
          return variations.isNotEmpty && variations.every((v) => v.name.isNotEmpty && v.price != null && v.price! > 0 && v.quantity != null && v.quantity! > 0);
        }
      case 2:
        return shippingDays != null;
      case 3:
        return true;
      default:
        return false;
    }
  }

  void nextStep() {
    if (currentStep < 3 && validateStep(currentStep)) {
      currentStep++;
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      currentStep--;
    }
  }

  // Add/remove images
  void addImage(String path) {
    images.add(path);
  }

  void removeImage(String path) {
    images.remove(path);
  }

  // Add/remove variations
  void addVariation(ProductVariation variation) {
    variations.add(variation);
  }

  void removeVariation(int index) {
    variations.removeAt(index);
  }

  // Reset all fields
  void reset() {
    currentStep = 0;
    productType = null;
    name = '';
    description = '';
    images.clear();
    price = null;
    discountedPrice = null;
    quantity = null;
    variations.clear();
    shippingDays = null;
  }

  Future<void> submitProduct() async {
    List<String> uploadedImagePaths = [];
    for (var image in images) {
      await CommonService.instance.uploadFileGivePath(XFile(image)).then((result) {
        if (result.status == true && result.data != null) {
          uploadedImagePaths.add(result.data!);
        }
      });
    }

    await ProductService.instance.addProduct(productType: productType!.name, name: name, description: description, images: jsonEncode(uploadedImagePaths), price: price.toString(), discountedPrice: discountedPrice.toString(), quantity: quantity.toString(), variations: jsonEncode(variations.map((u) => u.toJson()).toList()), shippingDays: shippingDays);

    loading = false;
    update();
    
    // Return success to parent screen
    Get.back(result: true);
    
    // Show success message
    Get.snackbar(
      'Success',
      'Product added successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}

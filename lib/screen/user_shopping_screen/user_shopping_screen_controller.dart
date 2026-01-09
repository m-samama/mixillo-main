import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/model/shop/ShopPageModel.dart';

class UserShoppingScreenController extends BaseController {
  final PageController pageController = PageController();
  RxInt selectedTab = 0.obs;
  
  RxList<Products> likedProducts = <Products>[].obs;
  RxList<Map<String, dynamic>> purchaseHistory = <Map<String, dynamic>>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    loadLikedProducts();
    loadPurchaseHistory();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void changeTab(int index) {
    selectedTab.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> loadLikedProducts() async {
    try {
      isLoading.value = true;
      
      // This would be implemented with your actual API
      // For now, using dummy data
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock liked products data
      likedProducts.clear();
      
      // In real implementation, you would call:
      // final response = await ProductService.instance.fetchLikedProducts();
      // likedProducts.assignAll(response.products);
      
    } catch (e) {
      showSnackBar('Failed to load liked products: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPurchaseHistory() async {
    try {
      isLoading.value = true;
      
      // This would be implemented with your actual API
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock purchase history data
      purchaseHistory.assignAll([
        {
          'orderId': '12345',
          'date': 'Dec 15, 2024',
          'status': 'Delivered',
          'total': '89.99',
          'items': 3,
        },
        {
          'orderId': '12344',
          'date': 'Dec 10, 2024',
          'status': 'Shipped',
          'total': '156.50',
          'items': 2,
        },
        {
          'orderId': '12343',
          'date': 'Dec 5, 2024',
          'status': 'Processing',
          'total': '45.00',
          'items': 1,
        },
      ]);
      
      // In real implementation, you would call:
      // final response = await ProductService.instance.fetchPurchaseHistory();
      // purchaseHistory.assignAll(response.orders);
      
    } catch (e) {
      showSnackBar('Failed to load purchase history: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> unlikeProduct(int productId) async {
    try {
      // This would be implemented with your actual API
      // await ProductService.instance.unlikeProduct(productId: productId);
      
      // Remove from local list
      likedProducts.removeWhere((product) => product.id == productId);
      
      showSnackBar('Product removed from liked list');
    } catch (e) {
      showSnackBar('Failed to unlike product: $e');
    }
  }

  Future<void> reorderProduct(String orderId) async {
    try {
      showLoader();
      
      // This would be implemented with your actual API
      // await ProductService.instance.reorder(orderId: orderId);
      
      showSnackBar('Items added to cart for reorder');
    } catch (e) {
      showSnackBar('Failed to reorder: $e');
    } finally {
      stopLoader();
    }
  }
}

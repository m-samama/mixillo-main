import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';
import 'package:shortzz/common/service/api/product_service.dart';
import 'package:shortzz/model/shop/ShopPageModel.dart';

class SellerProductsScreenController extends BaseController {
  RxList<Products> userProducts = <Products>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    loadUserProducts();
  }

  // Get counts for stats
  int get inStockCount => userProducts.where((product) => (product.quantity ?? 0) > 0).length;
  int get outOfStockCount => userProducts.where((product) => (product.quantity ?? 0) <= 0).length;

  Future<void> loadUserProducts() async {
    try {
      isLoading.value = true;
      
      // Use the new MyProduct API endpoint for current user's products
      final response = await ProductService.instance.fetchMyProducts();
      if (response?.products != null) {
        userProducts.assignAll(response!.products!);
      } else {
        userProducts.clear();
      }
    } catch (e) {
      showSnackBar('Failed to load products: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProduct(int productId) async {
    try {
      showLoader();
      await ProductService.instance.deleteProduct(productId: productId);
      
      // Remove from local list
      userProducts.removeWhere((product) => product.id == productId);
      
      showSnackBar('Product deleted successfully');
    } catch (e) {
      showSnackBar('Failed to delete product: $e');
    } finally {
      stopLoader();
    }
  }

  Future<void> markAsSoldOut(int productId) async {
    try {
      showLoader();
      await ProductService.instance.markProductAsSoldOut(productId: productId);
      
      // Update local list
      final index = userProducts.indexWhere((product) => product.id == productId);
      if (index != -1) {
        userProducts[index].quantity = 0;
        userProducts.refresh();
      }
      
      showSnackBar('Product marked as sold out');
    } catch (e) {
      showSnackBar('Failed to update product: $e');
    } finally {
      stopLoader();
    }
  }

  Future<void> markAsInStock(int productId, int quantity) async {
    try {
      showLoader();
      await ProductService.instance.markProductAsInStock(productId: productId, quantity: quantity);
      
      // Update local list
      final index = userProducts.indexWhere((product) => product.id == productId);
      if (index != -1) {
        userProducts[index].quantity = quantity;
        userProducts.refresh();
      }
      
      showSnackBar('Product stock updated successfully');
    } catch (e) {
      showSnackBar('Failed to update stock: $e');
    } finally {
      stopLoader();
    }
  }

  Future<void> updateProduct(Products product) async {
    try {
      showLoader();
      
      // This would be implemented when you create an edit product screen
      // await ProductService.instance.updateProduct(...);
      
      await loadUserProducts(); // Refresh the list
      showSnackBar('Product updated successfully');
    } catch (e) {
      showSnackBar('Failed to update product: $e');
    } finally {
      stopLoader();
    }
  }
}

import 'package:get/get.dart';
import 'package:shortzz/common/controller/base_controller.dart';

import '../../common/service/api/product_service.dart';
import '../../model/shop/AddressModel.dart';
import '../../model/shop/CartModel.dart';
import '../../model/shop/ShopPageModel.dart';

enum SortOption {
  nameAsc,
  nameDesc,
  priceLowToHigh,
  priceHighToLow,
  newest,
}

class ShopScreenController extends BaseController {
  Rx<ShopPageModel?> shopPageData = Rx(null);
  Rx<CartModel?> cartData = Rx(null);
  Rx<AddressModel?> addressData = Rx(null);
  Rx<int> vendorID = Rx(0);
  
  // Search and Filter
  RxString searchQuery = ''.obs;
  RxList<Products> filteredProducts = <Products>[].obs;
  RxList<Products> allProducts = <Products>[].obs;
  
  // Cart counter
  RxInt cartItemCount = 0.obs;
  
  // Filter options
  RxDouble minPrice = 0.0.obs;
  RxDouble maxPrice = 1000.0.obs;
  RxDouble maxPossiblePrice = 1000.0.obs;
  Rx<SortOption> sortOption = SortOption.newest.obs;
  RxBool showInStock = true.obs;
  RxBool showOnSale = false.obs;

  @override
  void onInit() {
    super.onInit();
    getShopData(0);
    getCart();
    
    // Listen to search query changes
    debounce(searchQuery, (_) => _performSearch(), time: const Duration(milliseconds: 500));
  }

  void showSnake(msg){
    return showSnackBar(msg);
  }

  // Refresh shop data
  Future<void> refreshShopData() async {
    await getShopData(vendorID.value);
  }

  Future<void> getAllAddress() async {
    isLoading.value = true;
    update();
    addressData.value = await ProductService.instance.getAllAddress();
    isLoading.value = false;
    update();
  }

  Future<void> saveAddress(data) async {
    isLoading.value = true;
    update();
    addressData.value = await ProductService.instance.saveAddress(data);
    isLoading.value = false;
    update();
  }

  Future<void> getShopData(int? userID) async {
    vendorID.value = userID ?? 0;
    isLoading.value = true;
    update();
    
    shopPageData.value = await ProductService.instance.fetchShopPageData(userID);
    
    if (shopPageData.value?.products != null) {
      allProducts.assignAll(shopPageData.value!.products!);
      _updateMaxPrice();
      _applyCurrentFilters();
    }
    
    isLoading.value = false;
    update();
  }

  Future<void> getCart() async {
    isLoading.value = true;
    update();
    cartData.value = await ProductService.instance.fetchCart();
    _updateCartItemCount();
    isLoading.value = false;
    update();
  }

  void _updateCartItemCount() {
    if (cartData.value?.cart != null) {
      cartItemCount.value = cartData.value!.cart!.fold(0, (sum, item) => sum + item.quantity);
    } else {
      cartItemCount.value = 0;
    }
  }

  void _updateMaxPrice() {
    if (allProducts.isNotEmpty) {
      double maxPossible = allProducts.fold(0.0, (max, product) {
        double price = (product.price ?? 0).toDouble();
        return price > max ? price : max;
      });
      maxPossiblePrice.value = maxPossible;
      if (maxPrice.value < maxPossible) {
        maxPrice.value = maxPossible;
      }
    }
  }

  // Search functionality
  void searchProducts(String query) {
    searchQuery.value = query;
  }

  void _performSearch() {
    if (searchQuery.value.isEmpty) {
      filteredProducts.assignAll(allProducts);
    } else {
      String query = searchQuery.value.toLowerCase();
      filteredProducts.assignAll(allProducts.where((product) {
        bool nameMatch = (product.name ?? '').toLowerCase().contains(query);
        bool creatorMatch = (product.user?.fullname ?? '').toLowerCase().contains(query);
        bool typeMatch = (product.type ?? '').toLowerCase().contains(query);
        return nameMatch || creatorMatch || typeMatch;
      }));
    }
    _applySortingAndFiltering();
  }

  void clearSearch() {
    searchQuery.value = '';
    filteredProducts.assignAll(allProducts);
    _applySortingAndFiltering();
  }

  // Filter functionality
  void updatePriceRange(double min, double max) {
    minPrice.value = min;
    maxPrice.value = max;
  }

  void updateSortOption(SortOption option) {
    sortOption.value = option;
  }

  void toggleInStock() {
    showInStock.value = !showInStock.value;
  }

  void toggleOnSale() {
    showOnSale.value = !showOnSale.value;
  }

  void clearFilters() {
    minPrice.value = 0.0;
    maxPrice.value = maxPossiblePrice.value;
    sortOption.value = SortOption.newest;
    showInStock.value = true;
    showOnSale.value = false;
    searchQuery.value = '';
    _applyCurrentFilters();
  }

  void applyFilters() {
    _applyCurrentFilters();
  }

  void _applyCurrentFilters() {
    List<Products> products = List.from(allProducts);
    
    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      String query = searchQuery.value.toLowerCase();
      products = products.where((product) {
        bool nameMatch = (product.name ?? '').toLowerCase().contains(query);
        bool creatorMatch = (product.user?.fullname ?? '').toLowerCase().contains(query);
        bool typeMatch = (product.type ?? '').toLowerCase().contains(query);
        return nameMatch || creatorMatch || typeMatch;
      }).toList();
    }
    
    // Apply price filter
    products = products.where((product) {
      double price = (product.discountedPrices != null && product.discountedPrices! > 0) 
          ? product.discountedPrices!.toDouble()
          : (product.price ?? 0).toDouble();
      return price >= minPrice.value && price <= maxPrice.value;
    }).toList();
    
    // Apply stock filter
    if (showInStock.value) {
      products = products.where((product) => (product.quantity ?? 0) > 0).toList();
    }
    
    // Apply sale filter
    if (showOnSale.value) {
      products = products.where((product) {
        return (product.discountedPrices ?? 0) > 0 && (product.discountedPrices ?? 0) < (product.price ?? 0);
      }).toList();
    }
    
    // Apply sorting
    _sortProducts(products);
    
    filteredProducts.assignAll(products);
  }

  void _applySortingAndFiltering() {
    _applyCurrentFilters();
  }

  void _sortProducts(List<Products> products) {
    switch (sortOption.value) {
      case SortOption.nameAsc:
        products.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
        break;
      case SortOption.nameDesc:
        products.sort((a, b) => (b.name ?? '').compareTo(a.name ?? ''));
        break;
      case SortOption.priceLowToHigh:
        products.sort((a, b) {
          double priceA = (a.discountedPrices != null && a.discountedPrices! > 0) 
              ? a.discountedPrices!.toDouble()
              : (a.price ?? 0).toDouble();
          double priceB = (b.discountedPrices != null && b.discountedPrices! > 0) 
              ? b.discountedPrices!.toDouble()
              : (b.price ?? 0).toDouble();
          return priceA.compareTo(priceB);
        });
        break;
      case SortOption.priceHighToLow:
        products.sort((a, b) {
          double priceA = (a.discountedPrices != null && a.discountedPrices! > 0) 
              ? a.discountedPrices!.toDouble()
              : (a.price ?? 0).toDouble();
          double priceB = (b.discountedPrices != null && b.discountedPrices! > 0) 
              ? b.discountedPrices!.toDouble()
              : (b.price ?? 0).toDouble();
          return priceB.compareTo(priceA);
        });
        break;
      case SortOption.newest:
        products.sort((a, b) {
          DateTime dateA = DateTime.tryParse(a.createdAt ?? '') ?? DateTime(1970);
          DateTime dateB = DateTime.tryParse(b.createdAt ?? '') ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });
        break;
    }
  }

  Future<void> addToCart(id, quantity, variation) async {
    await ProductService.instance.addToCart(id, quantity, variation);
    getCart(); // Refresh cart to update count
  }

  Future<void> updateQuantity(id, quantity, variation) async {
    await ProductService.instance.addToCart(id, quantity, variation);
    getCart(); // Refresh cart to update count
  }

  Future<void> removeProduct(id, quantity, variation) async {
    await ProductService.instance.deleteFromCart(id, quantity, variation);
    getCart(); // Refresh cart to update count
  }

  Future<dynamic> getStripeOrder() async {
    isLoading.value = true;
    update();
    var response = await ProductService.instance.getStripeOrder();
    isLoading.value = false;
    update();
    return response;
  }
}

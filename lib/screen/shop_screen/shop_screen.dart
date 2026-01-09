import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/widget/gradient_border.dart';
import '../../common/widget/loader_widget.dart';
import '../../model/shop/ShopPageModel.dart';
import '../../utilities/style_res.dart';
import '../../utilities/text_style_custom.dart';
import '../../utilities/theme_res.dart';
import '../cart_screen/cart_page.dart';
import 'product_details_screen.dart';
import 'shop_screen_controller.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => ShopScreenState();
}

class ShopScreenState extends State<ShopScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _openCartPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartPage()),
    );
  }

  void _showSearchBottomSheet(BuildContext context, ShopScreenController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchBottomSheet(controller: controller),
    );
  }

  void _showFilterBottomSheet(BuildContext context, ShopScreenController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(controller: controller),
    );
  }

  void _showAllCreators(BuildContext context, List<User> creators) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AllCreatorsBottomSheet(creators: creators),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopScreenController());
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      body: SafeArea(
        child: Obx(() {
          final isLoading = controller.isLoading.value;
          final shopData = controller.shopPageData.value;

          return isLoading
              ? const LoaderWidget()
              : RefreshIndicator(
                  onRefresh: () async {
                    await controller.refreshShopData();
                  },
                  child: CustomScrollView(
                    slivers: [
                      // Modern App Bar
                      SliverAppBar(
                        floating: true,
                        snap: true,
                        backgroundColor: scaffoldBackgroundColor(context),
                        elevation: 0,
                        automaticallyImplyLeading: false,
                        flexibleSpace: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.8),
                                Colors.transparent,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                              child: Row(
                                children: [
                                  Text(
                                    'Shop',
                                    style: TextStyleCustom.outFitMedium500(
                                      fontSize: 28,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Spacer(),
                                  // Search Button
                                  Container(
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.25),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () => _showSearchBottomSheet(context, controller),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          child: const Icon(
                                            Icons.search_rounded,
                                            color: Colors.white,
                                            size: 22,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Cart Button
                                  Stack(
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          gradient: StyleRes.themeGradient,
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: StyleRes.themeGradient.colors.first.withValues(alpha: 0.4),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(16),
                                            onTap: _openCartPage,
                                            child: Container(
                                              padding: const EdgeInsets.all(12),
                                              child: const Icon(
                                                Icons.shopping_cart_rounded,
                                                color: Colors.white,
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (controller.cartItemCount.value > 0)
                                        Positioned(
                                          right: -2,
                                          top: -2,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius: BorderRadius.circular(12),
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.2),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 20,
                                              minHeight: 20,
                                            ),
                                            child: Text(
                                              '${controller.cartItemCount.value}',
                                              style: TextStyleCustom.outFitSemiBold600(
                                                color: Colors.white,
                                                fontSize: 11,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Content
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),
                            
                            // Creators Section
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Text(
                                    'Creators',
                                    style: TextStyleCustom.outFitSemiBold600(
                                      fontSize: 20,
                                      color: primaryTextColor(context),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (shopData?.users != null && shopData!.users!.length > 5)
                                    TextButton(
                                      onPressed: () => _showAllCreators(context, shopData.users!),
                                      child: Text(
                                        'See All',
                                        style: TextStyleCustom.outFitMedium500(
                                          fontSize: 14,
                                          color: const Color(0xFF1255b4),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            VendorList(shopData?.users ?? []),
                            
                            const SizedBox(height: 32),
                            
                            // Featured Products Section
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Text(
                                    'Featured Products',
                                    style: TextStyleCustom.outFitSemiBold600(
                                      fontSize: 20,
                                      color: primaryTextColor(context),
                                    ),
                                  ),
                                  const Spacer(),
                                  // Filter Button
                                  IconButton(
                                    onPressed: () => _showFilterBottomSheet(context, controller),
                                    icon: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.tune,
                                        color: Color(0xFF1255b4),
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                      
                      // Products Grid
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            FeaturedProductGrid(controller.filteredProducts.isNotEmpty 
                                ? controller.filteredProducts 
                                : shopData?.products ?? []),
                          ]),
                        ),
                      ),
                    ],
                  ),
                );
        }),
      ),
    );
  }
}

class VendorList extends StatelessWidget {
  final List<User> list;

  const VendorList(this.list, {super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShopScreenController());

    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: list.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          if (index == 0) {
            return InkWell(
              onTap: () => controller.getShopData(0),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 90,
                child: Column(
                  children: [
                    GradientBorder(
                      onPressed: () => controller.getShopData(0),
                      strokeWidth: (controller.vendorID.value == 0) ? 3 : 0,
                      radius: 35,
                      gradient: (controller.vendorID.value == 0) ? StyleRes.themeGradient : null,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: const Color(0xFF1255b4).withValues(alpha: 0.1),
                          child: Icon(
                            Icons.apps,
                            color: const Color(0xFF1255b4),
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "All Products",
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 12,
                        color: (controller.vendorID.value == 0) 
                            ? const Color(0xFF1255b4)
                            : secondaryTextColor(context),
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          } else {
            final vendor = list[index - 1];
            return InkWell(
              onTap: () => controller.getShopData(vendor.id ?? 0),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 90,
                child: Column(
                  children: [
                    GradientBorder(
                      onPressed: () => controller.getShopData(vendor.id ?? 0),
                      strokeWidth: (controller.vendorID.value == vendor.id) ? 3 : 0,
                      radius: 35,
                      gradient: (controller.vendorID.value == vendor.id) ? StyleRes.themeGradient : null,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundImage: vendor.profilePhoto?.isNotEmpty == true 
                              ? NetworkImage(vendor.profilePhoto!) 
                              : null,
                          backgroundColor: Colors.grey[200],
                          child: vendor.profilePhoto?.isEmpty != false
                              ? Text(
                                  vendor.fullname?.isNotEmpty == true 
                                      ? vendor.fullname![0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      vendor.fullname ?? "Unknown",
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 12,
                        color: (controller.vendorID.value == vendor.id) 
                            ? const Color(0xFF1255b4)
                            : secondaryTextColor(context),
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class FeaturedProductGrid extends StatelessWidget {
  final List<Products> productList;

  const FeaturedProductGrid(this.productList, {super.key});

  @override
  Widget build(BuildContext context) {
    if (productList.isEmpty) {
      return Container(
        height: 200,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'No products found',
                style: TextStyleCustom.outFitMedium500(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try adjusting your filters or search terms',
                style: TextStyleCustom.outFitRegular400(
                  fontSize: 14,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: productList.length,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        final product = productList[index];
        User? creator = product.user;
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailsScreen(product: product, creator: creator),
              ),
            );
          },
          child: ProductCard(
            product: product,
            creator: creator,
          ),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  final Products product;
  final User? creator;

  const ProductCard({
    super.key,
    required this.product,
    this.creator,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopScreenController>();
    final imageUrl = product.images?.isNotEmpty == true ? product.images![0] : '';
    final hasDiscount = (product.discountedPrices ?? 0) > 0 && (product.discountedPrices ?? 0) < (product.price ?? 0);
    final discountPercentage = hasDiscount 
        ? (((product.price! - product.discountedPrices!) / product.price!) * 100).round()
        : 0;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: cardColor(context),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[200],
                            child: const Icon(
                              Icons.image,
                              color: Colors.grey,
                              size: 40,
                            ),
                          ),
                  ),
                ),
                
                // Discount Badge
                if (hasDiscount)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '-$discountPercentage%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                
                // Stock Status
                if ((product.quantity ?? 0) <= 0)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'OUT OF STOCK',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Add to Cart Button
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: StyleRes.themeGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: StyleRes.themeGradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: (product.quantity ?? 0) > 0
                            ? () {
                                controller.addToCart(product.id.toString(), 1, 0);
                                Get.snackbar(
                                  'Added to Cart',
                                  '${product.name} added to cart',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.green,
                                  colorText: Colors.white,
                                  duration: const Duration(seconds: 2),
                                );
                              }
                            : null,
                        child: Container(
                          width: 32,
                          height: 32,
                          child: const Icon(
                            Icons.add_shopping_cart,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Product Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name
                  Text(
                    product.name ?? 'No Name',
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 14,
                      color: primaryTextColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  // Creator Name
                  if (creator != null)
                    Text(
                      'by ${creator!.fullname ?? 'Unknown'}',
                      style: TextStyleCustom.outFitRegular400(
                        fontSize: 12,
                        color: secondaryTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  
                  const Spacer(),
                  
                  // Price Section
                  Row(
                    children: [
                      // Current Price
                      Text(
                        '\$${hasDiscount ? product.discountedPrices : product.price}',
                        style: TextStyleCustom.outFitSemiBold600(
                          fontSize: 16,
                          color: const Color(0xFF1255b4),
                        ),
                      ),
                      
                      // Original Price (if discounted)
                      if (hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '\$${product.price}',
                          style: TextStyleCustom.outFitRegular400(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ).copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Search Bottom Sheet
class SearchBottomSheet extends StatefulWidget {
  final ShopScreenController controller;

  const SearchBottomSheet({super.key, required this.controller});

  @override
  State<SearchBottomSheet> createState() => _SearchBottomSheetState();
}

class _SearchBottomSheetState extends State<SearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor(context),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Search Products',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 20,
                    color: primaryTextColor(context),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                widget.controller.searchProducts(value);
              },
              decoration: InputDecoration(
                hintText: 'Search by product name, creator, or type...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          widget.controller.clearSearch();
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF1255b4)),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Search Results
          Expanded(
            child: Obx(() {
              if (widget.controller.searchQuery.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Start typing to search products',
                        style: TextStyleCustom.outFitMedium500(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              final searchResults = widget.controller.filteredProducts;
              
              if (searchResults.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No products found',
                        style: TextStyleCustom.outFitMedium500(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try different keywords',
                        style: TextStyleCustom.outFitRegular400(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: searchResults.length,
                itemBuilder: (context, index) {
                  final product = searchResults[index];
                  return SearchResultTile(product: product);
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}

// Search Result Tile
class SearchResultTile extends StatelessWidget {
  final Products product;

  const SearchResultTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.images?.isNotEmpty == true ? product.images![0] : '';
    final hasDiscount = (product.discountedPrices ?? 0) > 0 && (product.discountedPrices ?? 0) < (product.price ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(product: product, creator: product.user),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 60,
                  height: 60,
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image),
                        ),
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name ?? 'No Name',
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 14,
                        color: primaryTextColor(context),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (product.user != null)
                      Text(
                        'by ${product.user!.fullname ?? 'Unknown'}',
                        style: TextStyleCustom.outFitRegular400(
                          fontSize: 12,
                          color: secondaryTextColor(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '\$${hasDiscount ? product.discountedPrices : product.price}',
                          style: TextStyleCustom.outFitSemiBold600(
                            fontSize: 14,
                            color: const Color(0xFF1255b4),
                          ),
                        ),
                        if (hasDiscount) ...[
                          const SizedBox(width: 6),
                          Text(
                            '\$${product.price}',
                            style: TextStyleCustom.outFitRegular400(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ).copyWith(
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // Arrow
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Filter Bottom Sheet
class FilterBottomSheet extends StatefulWidget {
  final ShopScreenController controller;

  const FilterBottomSheet({super.key, required this.controller});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor(context),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Filter Products',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 20,
                    color: primaryTextColor(context),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    widget.controller.clearFilters();
                  },
                  child: Text(
                    'Clear All',
                    style: TextStyleCustom.outFitMedium500(
                      color: const Color(0xFF1255b4),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Filter Options
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Range
                  Text(
                    'Price Range',
                    style: TextStyleCustom.outFitSemiBold600(
                      fontSize: 16,
                      color: primaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    return RangeSlider(
                      values: RangeValues(
                        widget.controller.minPrice.value,
                        widget.controller.maxPrice.value,
                      ),
                      max: widget.controller.maxPossiblePrice.value,
                      divisions: 20,
                      labels: RangeLabels(
                        '\$${widget.controller.minPrice.value.round()}',
                        '\$${widget.controller.maxPrice.value.round()}',
                      ),
                      onChanged: (RangeValues values) {
                        widget.controller.updatePriceRange(values.start, values.end);
                      },
                    );
                  }),
                  
                  const SizedBox(height: 24),
                  
                  // Sort By
                  Text(
                    'Sort By',
                    style: TextStyleCustom.outFitSemiBold600(
                      fontSize: 16,
                      color: primaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    return Column(
                      children: [
                        RadioListTile<SortOption>(
                          title: const Text('Name (A-Z)'),
                          value: SortOption.nameAsc,
                          groupValue: widget.controller.sortOption.value,
                          onChanged: (value) => widget.controller.updateSortOption(value!),
                        ),
                        RadioListTile<SortOption>(
                          title: const Text('Name (Z-A)'),
                          value: SortOption.nameDesc,
                          groupValue: widget.controller.sortOption.value,
                          onChanged: (value) => widget.controller.updateSortOption(value!),
                        ),
                        RadioListTile<SortOption>(
                          title: const Text('Price (Low to High)'),
                          value: SortOption.priceLowToHigh,
                          groupValue: widget.controller.sortOption.value,
                          onChanged: (value) => widget.controller.updateSortOption(value!),
                        ),
                        RadioListTile<SortOption>(
                          title: const Text('Price (High to Low)'),
                          value: SortOption.priceHighToLow,
                          groupValue: widget.controller.sortOption.value,
                          onChanged: (value) => widget.controller.updateSortOption(value!),
                        ),
                        RadioListTile<SortOption>(
                          title: const Text('Newest First'),
                          value: SortOption.newest,
                          groupValue: widget.controller.sortOption.value,
                          onChanged: (value) => widget.controller.updateSortOption(value!),
                        ),
                      ],
                    );
                  }),
                  
                  const SizedBox(height: 24),
                  
                  // Stock Status
                  Text(
                    'Availability',
                    style: TextStyleCustom.outFitSemiBold600(
                      fontSize: 16,
                      color: primaryTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(() {
                    return Column(
                      children: [
                        CheckboxListTile(
                          title: const Text('In Stock'),
                          value: widget.controller.showInStock.value,
                          onChanged: (value) => widget.controller.toggleInStock(),
                        ),
                        CheckboxListTile(
                          title: const Text('On Sale'),
                          value: widget.controller.showOnSale.value,
                          onChanged: (value) => widget.controller.toggleOnSale(),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
          
          // Apply Button
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.controller.applyFilters();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1255b4),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Apply Filters',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// All Creators Bottom Sheet
class AllCreatorsBottomSheet extends StatelessWidget {
  final List<User> creators;

  const AllCreatorsBottomSheet({super.key, required this.creators});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: scaffoldBackgroundColor(context),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'All Creators',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 20,
                    color: primaryTextColor(context),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          
          // Creators List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: creators.length,
              itemBuilder: (context, index) {
                final creator = creators[index];
                return CreatorTile(creator: creator);
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Creator Tile
class CreatorTile extends StatelessWidget {
  final User creator;

  const CreatorTile({super.key, required this.creator});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ShopScreenController>();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.pop(context);
          controller.getShopData(creator.id ?? 0);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Creator Avatar
              CircleAvatar(
                radius: 25,
                backgroundImage: creator.profilePhoto?.isNotEmpty == true 
                    ? NetworkImage(creator.profilePhoto!) 
                    : null,
                backgroundColor: Colors.grey[200],
                child: creator.profilePhoto?.isEmpty != false
                    ? Text(
                        creator.fullname?.isNotEmpty == true 
                            ? creator.fullname![0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      )
                    : null,
              ),
              
              const SizedBox(width: 16),
              
              // Creator Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      creator.fullname ?? 'Unknown Creator',
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 16,
                        color: primaryTextColor(context),
                      ),
                    ),
                    if (creator.username?.isNotEmpty == true)
                      Text(
                        '@${creator.username}',
                        style: TextStyleCustom.outFitRegular400(
                          fontSize: 14,
                          color: secondaryTextColor(context),
                        ),
                      ),
                  ],
                ),
              ),
              
              // Arrow
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
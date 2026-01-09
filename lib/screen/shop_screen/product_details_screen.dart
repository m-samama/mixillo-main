import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

import '../../model/shop/ShopPageModel.dart';
import 'shop_screen_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Products product;
  final User? creator;

  const ProductDetailsScreen({super.key, required this.product, this.creator});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedVariation = 0;
  int _quantity = 1;
  PageController _imagePageController = PageController();
  int _currentImageIndex = 0;

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final creator = widget.creator;
    final hasVariations = (product.variations != null && product.variations!.isNotEmpty);
    final images = product.images ?? [];
    final maxQuantity = hasVariations ? (product.variations![_selectedVariation].quantity ?? 10) : (product.quantity ?? 10);
    final price = hasVariations ? (product.variations![_selectedVariation].price ?? 0) : (product.price ?? 0);
    final discountPrice = hasVariations ? (product.variations![_selectedVariation].discountedPrice ?? 0) : (product.discountedPrices ?? 0);
    final description = product.description ?? '';
    final shippingDays = (product.shippingDays ?? 3).toString();
    final hasDiscount = discountPrice > 0 && discountPrice < price;
    final discountPercentage = hasDiscount 
        ? (((price - discountPrice) / price) * 100).round()
        : 0;

    final controller = Get.put(ShopScreenController());

    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.share, color: Colors.white, size: 20),
              onPressed: () {
                // Implement share functionality
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Content
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Carousel
                _buildImageCarousel(images, hasDiscount, discountPercentage),
                
                // Product Info Container
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    color: scaffoldBackgroundColor(context),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      
                      // Creator Info
                      if (creator != null) _buildCreatorInfo(creator),
                      
                      // Product Name and Price
                      _buildProductHeader(product, price, discountPrice, hasDiscount),
                      
                      // Variations
                      if (hasVariations) _buildVariationSelector(product),
                      
                      // Quantity Selector
                      _buildQuantitySelector(maxQuantity),
                      
                      // Description
                      _buildDescription(description),
                      
                      // Shipping Info
                      _buildShippingInfo(shippingDays),
                      
                      // Additional spacing for bottom navigation
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Navigation
          _buildBottomNavigation(context, controller, product, maxQuantity),
        ],
      ),
    );
  }

  Widget _buildImageCarousel(List<String> images, bool hasDiscount, int discountPercentage) {
    return Container(
      height: 400,
      child: Stack(
        children: [
          // Image PageView
          PageView.builder(
            controller: _imagePageController,
            onPageChanged: (index) {
              setState(() {
                _currentImageIndex = index;
              });
            },
            itemCount: images.isNotEmpty ? images.length : 1,
            itemBuilder: (context, index) {
              if (images.isEmpty) {
                return Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      size: 64,
                      color: Colors.grey,
                    ),
                  ),
                );
              }
              
              return Image.network(
                images[index],
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.image_not_supported,
                        size: 64,
                        color: Colors.grey,
                      ),
                    ),
                  );
                },
              );
            },
          ),
          
          // Discount Badge
          if (hasDiscount)
            Positioned(
              top: 60,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '-$discountPercentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          
          // Image Indicator
          if (images.length > 1)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  images.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentImageIndex == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentImageIndex == index 
                          ? Colors.white 
                          : Colors.white.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCreatorInfo(User creator) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                  style: TextStyleCustom.outFitSemiBold600(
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
          
          // Visit Store Button
          Container(
            decoration: BoxDecoration(
              gradient: StyleRes.themeGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  // Navigate to creator's store
                  final shopController = Get.find<ShopScreenController>();
                  Navigator.pop(context);
                  shopController.getShopData(creator.id ?? 0);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    'Visit Store',
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductHeader(Products product, int price, int discountPrice, bool hasDiscount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Name
          Text(
            product.name ?? 'Product Name',
            style: TextStyleCustom.outFitSemiBold600(
              fontSize: 24,
              color: primaryTextColor(context),
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Product Type
          if (product.type?.isNotEmpty == true)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                product.type!,
                style: TextStyleCustom.outFitMedium500(
                  fontSize: 12,
                  color: const Color(0xFF1255b4),
                ),
              ),
            ),
          
          const SizedBox(height: 16),
          
          // Price Section
          Row(
            children: [
              Text(
                '\$${hasDiscount ? discountPrice : price}',
                style: TextStyleCustom.outFitSemiBold600(
                  fontSize: 32,
                  color: const Color(0xFF1255b4),
                ),
              ),
              
              if (hasDiscount) ...[
                const SizedBox(width: 12),
                Text(
                  '\$${price}',
                  style: TextStyleCustom.outFitRegular400(
                    fontSize: 20,
                    color: Colors.grey[500],
                  ).copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Stock Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: (product.quantity ?? 0) > 0 
                  ? Colors.green.withValues(alpha: 0.1) 
                  : Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  (product.quantity ?? 0) > 0 ? Icons.check_circle : Icons.remove_circle,
                  color: (product.quantity ?? 0) > 0 ? Colors.green : Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  (product.quantity ?? 0) > 0 
                      ? 'In Stock (${product.quantity} available)' 
                      : 'Out of Stock',
                  style: TextStyleCustom.outFitMedium500(
                    fontSize: 14,
                    color: (product.quantity ?? 0) > 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariationSelector(Products product) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Variations',
            style: TextStyleCustom.outFitSemiBold600(
              fontSize: 18,
              color: primaryTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: List.generate(product.variations!.length, (index) {
              final variation = product.variations![index];
              final isSelected = _selectedVariation == index;
              
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedVariation = index;
                    _quantity = 1;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected ? StyleRes.themeGradient : null,
                    color: isSelected ? null : cardColor(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? Colors.transparent
                          : Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    variation.name ?? 'Option ${index + 1}',
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 14,
                      color: isSelected ? Colors.white : primaryTextColor(context),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector(int maxQuantity) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quantity',
            style: TextStyleCustom.outFitSemiBold600(
              fontSize: 18,
              color: primaryTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Decrease Button
              Container(
                decoration: BoxDecoration(
                  color: cardColor(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                ),
                child: IconButton(
                  onPressed: _quantity > 1 
                      ? () => setState(() => _quantity--) 
                      : null,
                  icon: const Icon(Icons.remove),
                  color: _quantity > 1 ? primaryTextColor(context) : Colors.grey,
                ),
              ),
              
              // Quantity Display
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: cardColor(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                ),
                child: Text(
                  '$_quantity',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 18,
                    color: primaryTextColor(context),
                  ),
                ),
              ),
              
              // Increase Button
              Container(
                decoration: BoxDecoration(
                  color: cardColor(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                ),
                child: IconButton(
                  onPressed: _quantity < maxQuantity 
                      ? () => setState(() => _quantity++) 
                      : null,
                  icon: const Icon(Icons.add),
                  color: _quantity < maxQuantity ? primaryTextColor(context) : Colors.grey,
                ),
              ),
              
              const Spacer(),
              
              // Max Quantity Info
              Text(
                'Max: $maxQuantity',
                style: TextStyleCustom.outFitRegular400(
                  fontSize: 14,
                  color: secondaryTextColor(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(String description) {
    if (description.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Description',
            style: TextStyleCustom.outFitSemiBold600(
              fontSize: 18,
              color: primaryTextColor(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
            ),
            child: Text(
              description,
              style: TextStyleCustom.outFitRegular400(
                fontSize: 14,
                color: primaryTextColor(context),
              ).copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingInfo(String shippingDays) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_shipping,
                color: Color(0xFF1255b4),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shipping Time',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 14,
                    color: primaryTextColor(context),
                  ),
                ),
                Text(
                  '$shippingDays days estimated delivery',
                  style: TextStyleCustom.outFitRegular400(
                    fontSize: 12,
                    color: secondaryTextColor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context, ShopScreenController controller, Products product, int maxQuantity) {
    final isOutOfStock = (product.quantity ?? 0) <= 0;
    
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        decoration: BoxDecoration(
          color: scaffoldBackgroundColor(context),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Favorite Button
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  onPressed: () {
                    // Implement favorite functionality
                    Get.snackbar(
                      'Added to Favorites',
                      'Product added to your favorites',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  icon: const Icon(Icons.favorite_border),
                  iconSize: 24,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Add to Cart Button
              Expanded(
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: isOutOfStock ? null : StyleRes.themeGradient,
                    color: isOutOfStock ? Colors.grey : null,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: isOutOfStock ? null : [
                      BoxShadow(
                        color: StyleRes.themeGradient.colors.first.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: isOutOfStock ? null : () {
                        controller.addToCart(product.id.toString(), _quantity, _selectedVariation);
                        Get.snackbar(
                          'Added to Cart',
                          '${product.name} (x$_quantity) added to cart',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.green,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      child: Container(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOutOfStock ? Icons.remove_shopping_cart : Icons.shopping_cart,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isOutOfStock ? 'Out of Stock' : 'Add to Cart',
                              style: TextStyleCustom.outFitSemiBold600(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

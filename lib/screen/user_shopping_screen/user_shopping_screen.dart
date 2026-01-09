import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/widget/loader_widget.dart';
import 'package:shortzz/model/shop/ShopPageModel.dart';
import 'package:shortzz/screen/user_shopping_screen/user_shopping_screen_controller.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class UserShoppingScreen extends StatelessWidget {
  const UserShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserShoppingScreenController());
    
    return Scaffold(
      backgroundColor: scaffoldBackgroundColor(context),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                color: scaffoldBackgroundColor(context),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 20,
                          color: Color(0xFF1255b4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'My Shopping',
                      style: TextStyleCustom.outFitSemiBold600(
                        fontSize: 20,
                        color: primaryTextColor(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Tab Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
              child: Obx(() {
                return Row(
                  children: [
                    Expanded(
                      child: _buildTabButton(
                        context,
                        'Liked Products',
                        Icons.favorite_outline,
                        controller.selectedTab.value == 0,
                        () => controller.changeTab(0),
                      ),
                    ),
                    Expanded(
                      child: _buildTabButton(
                        context,
                        'Purchase History',
                        Icons.shopping_bag_outlined,
                        controller.selectedTab.value == 1,
                        () => controller.changeTab(1),
                      ),
                    ),
                  ],
                );
              }),
            ),
            
            // Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const LoaderWidget();
                }
                
                return PageView(
                  controller: controller.pageController,
                  onPageChanged: controller.changeTab,
                  children: [
                    // Liked Products Tab
                    _buildLikedProductsTab(context, controller),
                    
                    // Purchase History Tab
                    _buildPurchaseHistoryTab(context, controller),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? LinearGradient(
            colors: [
              const Color(0xFF1255b4),
              const Color(0xFF0eb0e7),
            ],
          ) : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : secondaryTextColor(context),
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyleCustom.outFitMedium500(
                fontSize: 12,
                color: isSelected ? Colors.white : secondaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLikedProductsTab(BuildContext context, UserShoppingScreenController controller) {
    return Obx(() {
      final likedProducts = controller.likedProducts;
      
      if (likedProducts.isEmpty) {
        return _buildEmptyState(
          context,
          'No Liked Products',
          'Products you like will appear here.\nStart exploring and like products you love!',
          Icons.favorite_outline,
        );
      }
      
      return RefreshIndicator(
        onRefresh: () => controller.loadLikedProducts(),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: likedProducts.length,
          itemBuilder: (context, index) {
            final product = likedProducts[index];
            return LikedProductCard(
              product: product,
              onUnlike: () => controller.unlikeProduct(product.id!),
            );
          },
        ),
      );
    });
  }

  Widget _buildPurchaseHistoryTab(BuildContext context, UserShoppingScreenController controller) {
    return Obx(() {
      final purchaseHistory = controller.purchaseHistory;
      
      if (purchaseHistory.isEmpty) {
        return _buildEmptyState(
          context,
          'No Purchase History',
          'Your purchase history will appear here.\nStart shopping to see your orders!',
          Icons.shopping_bag_outlined,
        );
      }
      
      return RefreshIndicator(
        onRefresh: () => controller.loadPurchaseHistory(),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: purchaseHistory.length,
          itemBuilder: (context, index) {
            final purchase = purchaseHistory[index];
            return PurchaseHistoryCard(purchase: purchase);
          },
        ),
      );
    });
  }

  Widget _buildEmptyState(BuildContext context, String title, String description, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1255b4).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: const Color(0xFF1255b4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyleCustom.outFitSemiBold600(
                fontSize: 20,
                color: primaryTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: TextStyleCustom.outFitRegular400(
                fontSize: 14,
                color: secondaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class LikedProductCard extends StatelessWidget {
  final Products product;
  final VoidCallback onUnlike;

  const LikedProductCard({
    super.key,
    required this.product,
    required this.onUnlike,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.images?.isNotEmpty == true ? product.images![0] : '';
    final hasDiscount = (product.discountedPrices ?? 0) > 0 && (product.discountedPrices ?? 0) < (product.price ?? 0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Product Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 80,
                height: 80,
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
            
            const SizedBox(width: 16),
            
            // Product Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? 'No Name',
                    style: TextStyleCustom.outFitSemiBold600(
                      fontSize: 16,
                      color: primaryTextColor(context),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  if (product.user != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'by ${product.user!.fullname ?? 'Unknown'}',
                      style: TextStyleCustom.outFitRegular400(
                        fontSize: 12,
                        color: secondaryTextColor(context),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 8),
                  
                  // Price
                  Row(
                    children: [
                      Text(
                        '\$${hasDiscount ? product.discountedPrices : product.price}',
                        style: TextStyleCustom.outFitSemiBold600(
                          fontSize: 16,
                          color: const Color(0xFF1255b4),
                        ),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 8),
                        Text(
                          '\$${product.price}',
                          style: TextStyleCustom.outFitRegular400(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ).copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Stock Status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (product.quantity ?? 0) > 0 
                          ? Colors.green.withValues(alpha: 0.1) 
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (product.quantity ?? 0) > 0 ? 'In Stock' : 'Out of Stock',
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 12,
                        color: (product.quantity ?? 0) > 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Unlike Button
            InkWell(
              onTap: onUnlike,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(8),
                child: const Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseHistoryCard extends StatelessWidget {
  final Map<String, dynamic> purchase; // This would be a proper model in real implementation

  const PurchaseHistoryCard({super.key, required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Row(
              children: [
                Text(
                  'Order #${purchase['orderId'] ?? 'N/A'}',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 16,
                    color: primaryTextColor(context),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(purchase['status']).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    purchase['status'] ?? 'Unknown',
                    style: TextStyleCustom.outFitMedium500(
                      fontSize: 12,
                      color: _getStatusColor(purchase['status']),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Order Date
            Text(
              'Ordered on ${purchase['date'] ?? 'Unknown Date'}',
              style: TextStyleCustom.outFitRegular400(
                fontSize: 14,
                color: secondaryTextColor(context),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Total Amount
            Row(
              children: [
                Text(
                  'Total: ',
                  style: TextStyleCustom.outFitMedium500(
                    fontSize: 16,
                    color: primaryTextColor(context),
                  ),
                ),
                Text(
                  '\$${purchase['total'] ?? '0.00'}',
                  style: TextStyleCustom.outFitSemiBold600(
                    fontSize: 18,
                    color: const Color(0xFF1255b4),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // View order details
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1255b4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'View Details',
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 14,
                        color: const Color(0xFF1255b4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Reorder or track
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1255b4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Track Order',
                      style: TextStyleCustom.outFitMedium500(
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

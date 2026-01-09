import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/widget/loader_widget.dart';
import 'package:shortzz/model/shop/ShopPageModel.dart';
import 'package:shortzz/screen/add_product_screen/add_product_screen.dart';
import 'package:shortzz/screen/seller_products_screen/seller_products_screen_controller.dart';
import 'package:shortzz/utilities/style_res.dart';
import 'package:shortzz/utilities/text_style_custom.dart';
import 'package:shortzz/utilities/theme_res.dart';

class SellerProductsScreen extends StatelessWidget {
  const SellerProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SellerProductsScreenController());
    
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
                      'My Products',
                      style: TextStyleCustom.outFitSemiBold600(
                        fontSize: 20,
                        color: primaryTextColor(context),
                      ),
                    ),
                    const Spacer(),
                    // Add Product Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: StyleRes.themeGradient,
                        borderRadius: BorderRadius.circular(12),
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
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AddProductScreen()),
                            );
                            if (result == true) {
                              controller.loadUserProducts();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: TextStyleCustom.outFitMedium500(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const LoaderWidget();
                }
                
                final products = controller.userProducts;
                
                if (products.isEmpty) {
                  return _buildEmptyState(context, controller);
                }
                
                return RefreshIndicator(
                  onRefresh: () => controller.loadUserProducts(),
                  child: Column(
                    children: [
                      // Stats Bar
                      _buildStatsBar(context, controller),
                      
                      // Products List
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return ProductManagementCard(
                              product: product,
                              onEdit: () => _editProduct(context, controller, product),
                              onDelete: () => _deleteProduct(context, controller, product),
                              onToggleStock: () => _toggleStock(context, controller, product),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, SellerProductsScreenController controller) {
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
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Color(0xFF1255b4),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Products Yet',
              style: TextStyleCustom.outFitSemiBold600(
                fontSize: 20,
                color: primaryTextColor(context),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start selling by adding your first product.\nYou can upload photos, set prices, and manage inventory.',
              style: TextStyleCustom.outFitRegular400(
                fontSize: 14,
                color: secondaryTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                gradient: StyleRes.themeGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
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
                  onTap: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddProductScreen()),
                    );
                    if (result == true) {
                      controller.loadUserProducts();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_shopping_cart,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Add Your First Product',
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBar(BuildContext context, SellerProductsScreenController controller) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
          _buildStatItem(
            context,
            'Total Products',
            controller.userProducts.length.toString(),
            Icons.inventory_2_outlined,
            const Color(0xFF1255b4),
          ),
          const SizedBox(width: 24),
          _buildStatItem(
            context,
            'In Stock',
            controller.inStockCount.toString(),
            Icons.check_circle_outline,
            Colors.green,
          ),
          const SizedBox(width: 24),
          _buildStatItem(
            context,
            'Out of Stock',
            controller.outOfStockCount.toString(),
            Icons.remove_circle_outline,
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyleCustom.outFitSemiBold600(
              fontSize: 18,
              color: primaryTextColor(context),
            ),
          ),
          Text(
            label,
            style: TextStyleCustom.outFitRegular400(
              fontSize: 12,
              color: secondaryTextColor(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _editProduct(BuildContext context, SellerProductsScreenController controller, Products product) {
    // Navigate to edit product screen (you can create this)
    Get.snackbar(
      'Edit Product',
      'Edit functionality will be implemented',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _deleteProduct(BuildContext context, SellerProductsScreenController controller, Products product) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Product'),
          content: Text('Are you sure you want to delete "${product.name}"? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                controller.deleteProduct(product.id!);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _toggleStock(BuildContext context, SellerProductsScreenController controller, Products product) {
    if ((product.quantity ?? 0) > 0) {
      // Mark as sold out
      controller.markAsSoldOut(product.id!);
    } else {
      // Show dialog to set stock quantity
      _showStockDialog(context, controller, product);
    }
  }

  void _showStockDialog(BuildContext context, SellerProductsScreenController controller, Products product) {
    final TextEditingController quantityController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Stock'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('How many units of "${product.name}" do you want to add to stock?'),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final quantity = int.tryParse(quantityController.text);
                if (quantity != null && quantity > 0) {
                  Navigator.pop(context);
                  controller.markAsInStock(product.id!, quantity);
                }
              },
              child: const Text('Add Stock'),
            ),
          ],
        );
      },
    );
  }
}

class ProductManagementCard extends StatelessWidget {
  final Products product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStock;

  const ProductManagementCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStock,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.images?.isNotEmpty == true ? product.images![0] : '';
    final isInStock = (product.quantity ?? 0) > 0;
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
      child: Column(
        children: [
          // Product Info Row
          Padding(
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
                      const SizedBox(height: 4),
                      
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
                          color: isInStock ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isInStock ? 'In Stock (${product.quantity})' : 'Out of Stock',
                          style: TextStyleCustom.outFitMedium500(
                            fontSize: 12,
                            color: isInStock ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Actions Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                // Edit Button
                Expanded(
                  child: _buildActionButton(
                    context,
                    'Edit',
                    Icons.edit_outlined,
                    const Color(0xFF1255b4),
                    onEdit,
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Stock Toggle Button
                Expanded(
                  child: _buildActionButton(
                    context,
                    isInStock ? 'Mark Sold Out' : 'Add Stock',
                    isInStock ? Icons.remove_circle_outline : Icons.add_circle_outline,
                    isInStock ? Colors.orange : Colors.green,
                    onToggleStock,
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Delete Button
                Expanded(
                  child: _buildActionButton(
                    context,
                    'Delete',
                    Icons.delete_outline,
                    Colors.red,
                    onDelete,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyleCustom.outFitMedium500(
                fontSize: 10,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

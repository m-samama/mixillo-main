import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/widget/loader_widget.dart';
import '../checkout_screen/checkout_page.dart';
import '../shop_screen/shop_screen_controller.dart';

class CartPage extends StatefulWidget {
  const CartPage({Key? key}) : super(key: key);

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final ShopScreenController cartController = Get.put(ShopScreenController());

  @override
  void initState() {
    super.initState();
    cartController.getCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(iconTheme: const IconThemeData(color: Colors.black), title: const Text('Cart', style: TextStyle(color: Colors.black))),
      body: Obx(() {
        final isLoading = cartController.isLoading.value;
        return isLoading && cartController.cartData.value == null
            ? const LoaderWidget()
            : cartController.cartData.value!.cart!.isEmpty
            ? const Center(child: Text('Your cart is empty'))
            : Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: cartController.cartData.value!.cart!.length,
                itemBuilder: (context, index) {
                  final item = cartController.cartData.value!.cart![index];
                  return ListTile(
                    leading: Image.network(item.product!.images?.first ?? '', width: 50, height: 50, fit: BoxFit.cover),
                    title: Text(item.product!.name ?? ''),
                    subtitle: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (item.quantity > 1) {
                              cartController.updateQuantity(item.product!.id, item.quantity - 1, item.variation);
                            }
                          },
                        ),
                        Text('Qty: ${item.quantity}'),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            cartController.updateQuantity(item.product!.id, item.quantity + 1, item.variation);
                          },
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${item.quantity * item.product!.price!}'),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            cartController.removeProduct(item.product!.id, 1, item.variation);
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  //Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Sub Total:'), Obx(() => Text('₹${cartController.subTotal}'))]),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      //Text('Grand Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                      //Obx(() => Text('₹${cartController.grandTotal}', style: const TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => CheckoutPage()));
                    },
                    child: const Text('Proceed to Checkout'),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shortzz/common/functions/media_picker_helper.dart';

import '../../common/widget/custom_app_bar.dart';
import '../../languages/languages_keys.dart';
import 'add_product_screen_controller.dart';

enum CreateFeedType { feed, reel }

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AddProductScreenController>(
      init: AddProductScreenController(),
      builder: (controller) {
        return SafeArea(
          top: true,
          left: true,
          right: true,
          bottom: true,
          child: Scaffold(
            body: Column(
              children: [
                CustomAppBar(title: LKey.createProduct.tr),
                _StepperIndicator(currentStep: controller.currentStep),
                Expanded(
                  child: PageView(controller: _pageController, physics: const NeverScrollableScrollPhysics(), children: [_BasicInfoStep(), _PricingQuantityStep(), _ShippingStep(), _ReviewStep()]),
                ),
                Container(
                  margin: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (controller.currentStep > 0)
                        ElevatedButton(
                          onPressed: () {
                            controller.prevStep();
                            controller.update();
                            _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                          },
                          child: const Text('Back'),
                        ),
                      const Spacer(),

                      if (!controller.loading)
                        ElevatedButton(
                          onPressed: () {
                            if (controller.validateStep(controller.currentStep)) {
                              if (controller.currentStep == 3) {
                                controller.loading = true;
                                controller.update();
                                controller.submitProduct();
                                Navigator.of(context).pop();
                              } else {
                                controller.nextStep();
                                controller.update();
                                _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
                              }
                            } else {
                              Get.snackbar('Validation', 'Please complete this step before continuing.');
                            }
                          },
                          child: Text(controller.currentStep == 3 ? 'Submit' : 'Next'),
                        ),
                      if (controller.loading) const Center(child: CircularProgressIndicator()),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepperIndicator extends StatelessWidget {
  final int currentStep;

  const _StepperIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        4,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
          width: 24,
          height: 4,
          decoration: BoxDecoration(color: index <= currentStep ? Colors.blue : Colors.grey[300], borderRadius: BorderRadius.circular(2)),
        ),
      ),
    );
  }
}

class _BasicInfoStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddProductScreenController>();
    final nameController = TextEditingController(text: controller.name);
    final descController = TextEditingController(text: controller.description);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Product Type', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<ProductType>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Normal Product'),
                    value: ProductType.normal,
                    groupValue: controller.productType,
                    onChanged: (val) {
                      controller.productType = val;
                      controller.update();
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<ProductType>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Variation Product'),
                    value: ProductType.variation,
                    groupValue: controller.productType,
                    onChanged: (val) {
                      controller.productType = val;
                      controller.update();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Product Name', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: nameController,
              onChanged: (val) {
                controller.name = val;
              },
              decoration: const InputDecoration(hintText: 'Enter product name'),
            ),
            const SizedBox(height: 16),
            Text('Description', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: descController,
              onChanged: (val) {
                controller.description = val;
              },
              decoration: const InputDecoration(hintText: 'Enter description'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Text('Images', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ...controller.images.map(
                  (img) => Stack(
                    alignment: Alignment.topRight,
                    children: [
                      Image.file(File(img), width: 80, height: 80, fit: BoxFit.cover),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          controller.removeImage(img);
                          controller.update();
                        },
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    final picked = await MediaPickerHelper.shared.multipleImages();
                    if (picked.isNotEmpty) {
                      for (final xfile in picked) {
                        if (!controller.images.contains(xfile.path)) {
                          controller.addImage(xfile.path);
                        }
                      }
                      controller.update();
                    }
                  },
                  child: Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.add_a_photo)),
                ),
              ],
            ),
            if (controller.images.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text('At least one image required', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}

class _PricingQuantityStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddProductScreenController>();
    if (controller.productType == ProductType.normal) {
      final priceController = TextEditingController(text: controller.price?.toString() ?? '');
      final discountedController = TextEditingController(text: controller.discountedPrice?.toString() ?? '');
      final qtyController = TextEditingController(text: controller.quantity?.toString() ?? '');
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Price', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              onChanged: (val) {
                controller.price = double.tryParse(val);
              },
              decoration: const InputDecoration(hintText: 'Enter price'),
            ),
            const SizedBox(height: 16),
            Text('Discounted Price', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: discountedController,
              keyboardType: TextInputType.number,
              onChanged: (val) {
                controller.discountedPrice = double.tryParse(val);
              },
              decoration: const InputDecoration(hintText: 'Enter discounted price (optional)'),
            ),
            const SizedBox(height: 16),
            Text('Quantity', style: Theme.of(context).textTheme.titleMedium),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              onChanged: (val) {
                controller.quantity = int.tryParse(val);
              },
              decoration: const InputDecoration(hintText: 'Enter quantity'),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Variations', style: Theme.of(context).textTheme.titleMedium),
            ...List.generate(controller.variations.length, (i) {
              final v = controller.variations[i];
              final nameController = TextEditingController(text: v.name);
              final priceController = TextEditingController(text: v.price?.toString() ?? '');
              final discountedController = TextEditingController(text: v.discountedPrice?.toString() ?? '');
              final qtyController = TextEditingController(text: v.quantity?.toString() ?? '');
              return Card(
                color: Colors.white,
                elevation: 5,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: nameController,
                              onChanged: (val) {
                                v.name = val;
                              },
                              decoration: const InputDecoration(labelText: 'Variation Name'),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              controller.removeVariation(i);
                              controller.update();
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceController,
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                v.price = double.tryParse(val);
                              },
                              decoration: const InputDecoration(labelText: 'Price'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: discountedController,
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                v.discountedPrice = double.tryParse(val);
                              },
                              decoration: const InputDecoration(labelText: 'Discounted Price'),
                            ),
                          ),
                        ],
                      ),
                      TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          v.quantity = int.tryParse(val);
                        },
                        decoration: const InputDecoration(labelText: 'Quantity'),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                controller.addVariation(ProductVariation(name: '', price: null, discountedPrice: null, quantity: null));
                controller.update();
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Variation'),
            ),
            if (controller.variations.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Text('At least one variation required', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      );
    }
  }
}

class _ShippingStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddProductScreenController>();
    final shippingController = TextEditingController(text: controller.shippingDays?.toString() ?? '');
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shipping Days', style: Theme.of(context).textTheme.titleMedium),
          TextField(
            controller: shippingController,
            onChanged: (val) {
              controller.shippingDays = val;
            },
            decoration: const InputDecoration(hintText: 'Enter shipping days'),
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AddProductScreenController>();
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Review Product', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            Text('Type: ${controller.productType == ProductType.normal ? 'Normal' : 'Variation'}'),
            Text('Name: ${controller.name}'),
            Text('Description: ${controller.description}'),
            const Text('Images:'),
            Wrap(spacing: 8, children: controller.images.map((img) => Image.file(File(img), width: 60, height: 60, fit: BoxFit.cover)).toList()),
            const SizedBox(height: 16),
            if (controller.productType == ProductType.normal) ...[
              Text('Price: ${controller.price ?? '-'}'),
              Text('Discounted Price: ${controller.discountedPrice ?? '-'}'),
              Text('Quantity: ${controller.quantity ?? '-'}'),
            ] else ...[
              const Text('Variations:'),
              ...controller.variations.map((v) => Text('${v.name} | Price: ${v.price ?? '-'} | Discounted: ${v.discountedPrice ?? '-'} | Qty: ${v.quantity ?? '-'}')),
            ],
            const SizedBox(height: 16),
            Text('Shipping Days: ${controller.shippingDays ?? '-'}'),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../common/widget/loader_widget.dart';
import '../shop_screen/shop_screen_controller.dart';
import 'AddAddress.dart';

class CheckoutPage extends StatefulWidget {
  CheckoutPage({Key? key}) : super(key: key);

  @override
  State<CheckoutPage> createState() => CheckoutState();
}

class CheckoutState extends State<CheckoutPage> {
  final ShopScreenController cartController = Get.put(ShopScreenController());

  @override
  void initState() {
    super.initState();
    cartController.getAllAddress();
  }

  Future<void> makePayment() async {
    try {
      var data = await cartController.getStripeOrder();
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          // Set to true for custom flow
          customFlow: false,
          // Main params
          merchantDisplayName: 'Mixillo',
          paymentIntentClientSecret: data['paymentIntent'],
          // Customer keys
          customerEphemeralKeySecret: data['ephemeralKey'],
          customerId: data['customer'],
          // Extra options
          /*applePay: const PaymentSheetApplePay(
            merchantCountryCode: 'US',
          ),
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'US',
            testEnv: true,
          ),*/
        ),
      );
      await Stripe.instance.presentPaymentSheet();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Address', style: TextStyle(color: Colors.black)),
        actions: [
          InkWell(
            onTap: () => {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AddAddress())).then((value) => {cartController.getAllAddress()})
            },
            child: Container(
              margin: const EdgeInsets.only(top: 20, right: 15),
              child: Text("+ ADD A NEW ADDRESS", style: GoogleFonts.inter(color: Colors.black, fontSize: 14)
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: true,
        bottom: true,
        left: true,
        right: true,
        child: Obx(() {
          final isLoading = cartController.isLoading.value;
          return isLoading && cartController.cartData.value == null ? const LoaderWidget() :
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.all(20),
                child: const Text("Select delivery address", style: TextStyle(fontFamily: "Metropolis", fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: ListView.builder(
                    itemCount: cartController.addressData.value!.address!.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {

                      final addressList = cartController.addressData.value!.address![index];

                      return InkWell(
                        onTap: () => {
                          //setAddress(index)
                        },
                        child: Container(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.fromLTRB(15, 10, 15, 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(width: 20),
                              if(addressList.isSelected)
                                const Icon(
                                  Icons.radio_button_checked,
                                  color: Colors.blue,
                                  size: 20,
                                ),

                              if(!addressList.isSelected)
                                const Icon(
                                  Icons.radio_button_unchecked,
                                  color: Colors.grey,
                                  size: 20,
                                ),

                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("${addressList.address1} ${addressList.address2}", style: const TextStyle(fontFamily: "Metropolis", fontWeight: FontWeight.w500, fontSize: 14, color: Colors.black)),
                                    const SizedBox(height: 10),
                                    Text("${addressList.city}, ${addressList.state}", style: const TextStyle(fontFamily: "Metropolis", fontWeight: FontWeight.w500, fontSize: 12, color: Colors.black)),
                                    const SizedBox(height: 10),
                                    Text("${addressList.country} - ${addressList.zip}", style: const TextStyle(fontFamily: "Metropolis", fontWeight: FontWeight.w500, fontSize: 12, color: Colors.black)),
                                    const SizedBox(height: 10),
                                    Text("Landmark: ${addressList.landmark}", style: const TextStyle(fontFamily: "Metropolis", fontWeight: FontWeight.w500, fontSize: 12, color: Colors.black)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),

                              if(addressList.isDefault == 1)
                                Container(
                                  decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(10)
                                  ),
                                  padding: const EdgeInsets.fromLTRB(10, 5, 10, 5),
                                  child: Text("Default", style: GoogleFonts.inter(fontSize: 12, color: Colors.white), textAlign: TextAlign.center,),
                                ),
                            ],
                          ),
                        ),
                      );
                    }
                ),
              ),

              if(!isLoading)
              Container(
                padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
                color: Colors.black,
                child: InkWell(
                  onTap: () => {
                    makePayment()
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Text("PROCEED", style: GoogleFonts.inter(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 20, color: Colors.white)
                    ],
                  ),
                ),
              ),

              if(isLoading)
                const Center(child: CircularProgressIndicator())
            ],
          );
        }),
      ),
    );
  }
}
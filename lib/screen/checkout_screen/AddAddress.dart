import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../shop_screen/shop_screen_controller.dart';

class AddAddress extends StatefulWidget {
  const AddAddress({Key? key}) : super(key: key);

  @override
  State<AddAddress> createState() => AddAddressState();
}

class AddAddressState extends State<AddAddress> {
  final ShopScreenController cartController = Get.put(ShopScreenController());

  var address1Controller = TextEditingController();
  var address2Controller = TextEditingController();
  var cityController = TextEditingController();
  var stateController = TextEditingController();
  var countryController = TextEditingController();
  var zipController = TextEditingController();
  var landmarkController = TextEditingController();
  var loading = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> saveData() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {});

    if(address1Controller.text.toString() == ""){
      cartController.showSnake("Enter Address");
      return;
    }
    if(address2Controller.text.toString() == ""){
      cartController.showSnake("Enter Address");
      return;
    }
    if(cityController.text.toString() == ""){
      cartController.showSnake("Enter City");
      return;
    }
    if(stateController.text.toString() == ""){
      cartController.showSnake("Enter State");
      return;
    }

    if(countryController.text.toString() == ""){
      cartController.showSnake("Enter Country");
      return;
    }
    if(zipController.text.toString() == ""){
      cartController.showSnake("Enter ZIP");
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    loading = true;
    setState(() {});


    cartController.saveAddress({
      "address1": address1Controller.text.toString(),
      "address2": address2Controller.text.toString(),
      "landmark": landmarkController.text.toString(),
      "city": cityController.text.toString(),
      "state": stateController.text.toString(),
      "country": countryController.text.toString(),
      "zip": zipController.text.toString(),
    });

    loading = false;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          top: true,
          bottom: true,
          left: true,
          right: true,
          child: ListView(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
                child: Row(
                    children: [
                      InkWell(
                        onTap: () => {
                          Navigator.of(context).pop()
                        },
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text("Add Address", style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600))
                    ]
                ),
              ),
              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("Address Line 1", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: address1Controller,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),
              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("Address Line 2", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: address2Controller,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),
              Container(
                  margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: const Text("Landmark (Optional)", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: landmarkController,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
              ),


              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("City", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: cityController,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),

              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("State", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: stateController,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),
              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("Country", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: countryController,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),
              Container(
                  margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: const Text("ZIP Code", style: TextStyle(color: Colors.black, fontFamily: "Metropolis", fontSize: 18))
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: TextField(
                  controller: zipController,
                  style: const TextStyle(color: Colors.black),
                  cursorColor: Colors.grey,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderSide: const BorderSide(color: Colors.white),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Colors.white),
                    ),
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    fillColor: Colors.white,
                    filled: true,
                  ),
                  maxLines: 1,
                ),
              ),

              if(!loading)
                InkWell(
                  onTap: () => {
                    saveData()
                  },
                  child: Container(
                    margin: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.all(Radius.circular(10))
                    ),
                    padding: const EdgeInsets.fromLTRB(25, 20, 25, 20),
                    child: Text("SAVE", style: GoogleFonts.inter(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold), textAlign: TextAlign.center,),
                  ),
                ),

              if(loading)
                const Center(
                  child: CircularProgressIndicator(),
                )
            ],
          ),
        ),
      ),
    );
  }
}
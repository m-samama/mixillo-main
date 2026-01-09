
class AddressModel {
  List<Address>? address;

  AddressModel({this.address});

  AddressModel.fromJson(Map<String, dynamic> json) {
    if (json['address'] != null) {
      address = <Address>[];
      json['address'].forEach((v) {
        address!.add(Address.fromJson(v));
      });
    }
  }
}

class Address {
  int id = 0;
  String address1 = "";
  String address2 = "";
  String landmark = "";
  String city = "";
  String state = "";
  String country = "";
  String zip = "";
  int isDefault = 0;
  bool isSelected = false;

  Address.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    address1 = json['address1'];
    landmark = json['landmark'] ?? "";
    address2 = json['address2'];
    city = json['city'];
    state = json['state'];
    country = json['country'];
    zip = json['zip'];
    isDefault = json['is_default'];
    if(isDefault == 1) {
      isSelected = true;
    }
  }
}

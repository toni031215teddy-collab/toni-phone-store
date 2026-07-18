class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String? shopName;
  final String? shopAddress;
  final String? shopPhone;
  final String createdAt;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.shopName,
    this.shopAddress,
    this.shopPhone,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'shop_name': shopName,
      'shop_address': shopAddress,
      'shop_phone': shopPhone,
      'created_at': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      shopName: map['shop_name'],
      shopAddress: map['shop_address'],
      shopPhone: map['shop_phone'],
      createdAt: map['created_at'],
    );
  }
}

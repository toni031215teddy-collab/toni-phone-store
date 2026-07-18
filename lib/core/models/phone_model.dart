class PhoneModel {
  final int? id;
  final String brand;
  final String model;
  final String? ram;
  final String? storage;
  final String? color;
  final String? imei1;
  final String? imei2;
  final double buyingPrice;
  final double sellingPrice;
  final String? supplier;
  final String status; // available, reserved, sold
  final String? notes;
  final String? imagePath;
  final String? dateReceived;
  final String createdAt;

  PhoneModel({
    this.id,
    required this.brand,
    required this.model,
    this.ram,
    this.storage,
    this.color,
    this.imei1,
    this.imei2,
    required this.buyingPrice,
    required this.sellingPrice,
    this.supplier,
    this.status = 'available',
    this.notes,
    this.imagePath,
    this.dateReceived,
    required this.createdAt,
  });

  double get profit => sellingPrice - buyingPrice;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'ram': ram,
      'storage': storage,
      'color': color,
      'imei1': imei1,
      'imei2': imei2,
      'buying_price': buyingPrice,
      'selling_price': sellingPrice,
      'supplier': supplier,
      'status': status,
      'notes': notes,
      'image_path': imagePath,
      'date_received': dateReceived,
      'created_at': createdAt,
    };
  }

  factory PhoneModel.fromMap(Map<String, dynamic> map) {
    return PhoneModel(
      id: map['id'],
      brand: map['brand'],
      model: map['model'],
      ram: map['ram'],
      storage: map['storage'],
      color: map['color'],
      imei1: map['imei1'],
      imei2: map['imei2'],
      buyingPrice: (map['buying_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      supplier: map['supplier'],
      status: map['status'] ?? 'available',
      notes: map['notes'],
      imagePath: map['image_path'],
      dateReceived: map['date_received'],
      createdAt: map['created_at'],
    );
  }

  PhoneModel copyWith({
    int? id,
    String? brand,
    String? model,
    String? ram,
    String? storage,
    String? color,
    String? imei1,
    String? imei2,
    double? buyingPrice,
    double? sellingPrice,
    String? supplier,
    String? status,
    String? notes,
    String? imagePath,
    String? dateReceived,
    String? createdAt,
  }) {
    return PhoneModel(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      ram: ram ?? this.ram,
      storage: storage ?? this.storage,
      color: color ?? this.color,
      imei1: imei1 ?? this.imei1,
      imei2: imei2 ?? this.imei2,
      buyingPrice: buyingPrice ?? this.buyingPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      supplier: supplier ?? this.supplier,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      dateReceived: dateReceived ?? this.dateReceived,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

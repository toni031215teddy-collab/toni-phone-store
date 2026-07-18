class CustomerModel {
  final int? id;
  final String name;
  final String? phoneNumber;
  final String? notes;
  final String createdAt;

  CustomerModel({
    this.id,
    required this.name,
    this.phoneNumber,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      id: map['id'],
      name: map['name'],
      phoneNumber: map['phone_number'],
      notes: map['notes'],
      createdAt: map['created_at'],
    );
  }

  CustomerModel copyWith({
    int? id,
    String? name,
    String? phoneNumber,
    String? notes,
    String? createdAt,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

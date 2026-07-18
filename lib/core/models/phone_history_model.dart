class PhoneHistoryModel {
  final int? id;
  final int phoneId;
  final String action;
  final String? description;
  final String createdAt;

  PhoneHistoryModel({
    this.id,
    required this.phoneId,
    required this.action,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_id': phoneId,
      'action': action,
      'description': description,
      'created_at': createdAt,
    };
  }

  factory PhoneHistoryModel.fromMap(Map<String, dynamic> map) {
    return PhoneHistoryModel(
      id: map['id'],
      phoneId: map['phone_id'],
      action: map['action'],
      description: map['description'],
      createdAt: map['created_at'],
    );
  }
}

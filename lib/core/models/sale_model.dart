class SaleModel {
  final int? id;
  final int phoneId;
  final int customerId;
  final double salePrice;
  final double amountPaid;
  final double creditAmount;
  final String paymentMethod;
  final int warrantyMonths;
  final String saleDate;
  final String? notes;
  final String createdAt;

  // Joined fields (not stored in DB)
  final String? phoneBrand;
  final String? phoneModel;
  final String? customerName;

  SaleModel({
    this.id,
    required this.phoneId,
    required this.customerId,
    required this.salePrice,
    double? amountPaid,
    double? creditAmount,
    this.paymentMethod = 'cash',
    this.warrantyMonths = 0,
    required this.saleDate,
    this.notes,
    required this.createdAt,
    this.phoneBrand,
    this.phoneModel,
    this.customerName,
  })  : amountPaid = amountPaid ?? salePrice,
        creditAmount = creditAmount ?? 0;

  bool get hasCredit => creditAmount > 0;
  bool get isFullyPaid => creditAmount <= 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'phone_id': phoneId,
      'customer_id': customerId,
      'sale_price': salePrice,
      'amount_paid': amountPaid,
      'credit_amount': creditAmount,
      'payment_method': paymentMethod,
      'warranty_months': warrantyMonths,
      'sale_date': saleDate,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory SaleModel.fromMap(Map<String, dynamic> map) {
    return SaleModel(
      id: map['id'],
      phoneId: map['phone_id'],
      customerId: map['customer_id'],
      salePrice: (map['sale_price'] as num).toDouble(),
      amountPaid: (map['amount_paid'] as num?)?.toDouble() ??
          (map['sale_price'] as num).toDouble(),
      creditAmount: (map['credit_amount'] as num?)?.toDouble() ?? 0,
      paymentMethod: map['payment_method'] ?? 'cash',
      warrantyMonths: map['warranty_months'] ?? 0,
      saleDate: map['sale_date'],
      notes: map['notes'],
      createdAt: map['created_at'],
      phoneBrand: map['brand'],
      phoneModel: map['model'],
      customerName: map['customer_name'],
    );
  }
}

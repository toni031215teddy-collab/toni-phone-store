class CreditPaymentModel {
  final int? id;
  final int saleId;
  final int customerId;
  final double amount;
  final String? note;
  final String paidAt;

  CreditPaymentModel({
    this.id,
    required this.saleId,
    required this.customerId,
    required this.amount,
    this.note,
    required this.paidAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sale_id': saleId,
      'customer_id': customerId,
      'amount': amount,
      'note': note,
      'paid_at': paidAt,
    };
  }

  factory CreditPaymentModel.fromMap(Map<String, dynamic> map) {
    return CreditPaymentModel(
      id: map['id'],
      saleId: map['sale_id'],
      customerId: map['customer_id'],
      amount: (map['amount'] as num).toDouble(),
      note: map['note'],
      paidAt: map['paid_at'],
    );
  }
}

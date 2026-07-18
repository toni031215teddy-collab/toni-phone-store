import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/sale_model.dart';
import '../models/credit_payment_model.dart';

class SalesProvider extends ChangeNotifier {
  List<SaleModel> _sales = [];
  bool _isLoading = false;

  List<SaleModel> get sales => _sales;
  bool get isLoading => _isLoading;

  double get totalRevenue =>
      _sales.fold(0, (sum, s) => sum + s.amountPaid);

  Future<void> loadSales() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery('''
      SELECT s.*, p.brand, p.model, c.name as customer_name
      FROM sales s
      LEFT JOIN phones p ON s.phone_id = p.id
      LEFT JOIN customers c ON s.customer_id = c.id
      ORDER BY s.created_at DESC
    ''');
    _sales = result.map((m) => SaleModel.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addSale(SaleModel sale) async {
    final db = await DatabaseHelper.instance.database;
    final map = sale.toMap()..remove('id');
    final id = await db.insert('sales', map);
    await loadSales();
    return id;
  }

  // Record a credit payment — reduces the credit_amount on the sale
  Future<void> recordCreditPayment({
    required int saleId,
    required int customerId,
    required double amount,
    String? note,
  }) async {
    final db = await DatabaseHelper.instance.database;

    // Get current sale
    final saleResult =
        await db.query('sales', where: 'id = ?', whereArgs: [saleId]);
    if (saleResult.isEmpty) return;

    final currentCredit =
        (saleResult.first['credit_amount'] as num).toDouble();
    final newCredit = (currentCredit - amount).clamp(0.0, double.infinity);
    final newAmountPaid =
        (saleResult.first['amount_paid'] as num).toDouble() + amount;

    // Update sale
    await db.update(
      'sales',
      {
        'credit_amount': newCredit,
        'amount_paid': newAmountPaid,
        'payment_method': newCredit <= 0 ? 'cash' : 'credit',
      },
      where: 'id = ?',
      whereArgs: [saleId],
    );

    // Save credit payment record
    final payment = CreditPaymentModel(
      saleId: saleId,
      customerId: customerId,
      amount: amount,
      note: note,
      paidAt: DateTime.now().toIso8601String(),
    );
    await db.insert('credit_payments', payment.toMap()..remove('id'));

    await loadSales();
  }

  // Get credit payments for a specific sale
  Future<List<CreditPaymentModel>> getCreditPayments(int saleId) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query(
      'credit_payments',
      where: 'sale_id = ?',
      whereArgs: [saleId],
      orderBy: 'paid_at DESC',
    );
    return result.map((m) => CreditPaymentModel.fromMap(m)).toList();
  }

  List<SaleModel> getTodaySales() {
    final today = DateTime.now();
    return _sales.where((s) {
      final saleDate = DateTime.tryParse(s.saleDate);
      if (saleDate == null) return false;
      return saleDate.year == today.year &&
          saleDate.month == today.month &&
          saleDate.day == today.day;
    }).toList();
  }

  List<SaleModel> getSalesByCustomer(int customerId) {
    return _sales.where((s) => s.customerId == customerId).toList();
  }

  double getTodayRevenue() {
    return getTodaySales().fold(0, (sum, s) => sum + s.amountPaid);
  }

  // Get total credit owed by a customer
  double getCustomerCredit(int customerId) {
    return getSalesByCustomer(customerId)
        .fold(0.0, (sum, s) => sum + s.creditAmount);
  }
}

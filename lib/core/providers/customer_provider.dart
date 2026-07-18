import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/customer_model.dart';

class CustomerProvider extends ChangeNotifier {
  List<CustomerModel> _customers = [];
  bool _isLoading = false;

  List<CustomerModel> get customers => _customers;
  bool get isLoading => _isLoading;

  Future<void> loadCustomers() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('customers', orderBy: 'name ASC');
    _customers = result.map((m) => CustomerModel.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addCustomer(CustomerModel customer) async {
    final db = await DatabaseHelper.instance.database;
    final map = customer.toMap()..remove('id');
    final id = await db.insert('customers', map);
    await loadCustomers();
    return id;
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('customers', customer.toMap(),
        where: 'id = ?', whereArgs: [customer.id]);
    await loadCustomers();
  }

  Future<void> deleteCustomer(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('customers', where: 'id = ?', whereArgs: [id]);
    await loadCustomers();
  }

  CustomerModel? getCustomerById(int id) {
    try {
      return _customers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/phone_model.dart';
import '../models/phone_history_model.dart';

class PhoneProvider extends ChangeNotifier {
  List<PhoneModel> _phones = [];
  bool _isLoading = false;

  List<PhoneModel> get phones => _phones;
  bool get isLoading => _isLoading;

  List<PhoneModel> get availablePhones =>
      _phones.where((p) => p.status == 'available').toList();

  List<PhoneModel> get soldPhones =>
      _phones.where((p) => p.status == 'sold').toList();

  Future<void> loadPhones() async {
    _isLoading = true;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('phones', orderBy: 'created_at DESC');
    _phones = result.map((m) => PhoneModel.fromMap(m)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addPhone(PhoneModel phone) async {
    final db = await DatabaseHelper.instance.database;
    final map = phone.toMap()..remove('id');
    final id = await db.insert('phones', map);
    await _addHistory(id, 'Added', 'Phone added to inventory');
    await loadPhones();
    return id;
  }

  Future<void> updatePhone(PhoneModel phone) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('phones', phone.toMap(),
        where: 'id = ?', whereArgs: [phone.id]);
    await _addHistory(phone.id!, 'Updated', 'Phone details updated');
    await loadPhones();
  }

  Future<void> deletePhone(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('phones', where: 'id = ?', whereArgs: [id]);
    await db.delete('phone_history', where: 'phone_id = ?', whereArgs: [id]);
    await loadPhones();
  }

  Future<void> markAsSold(int phoneId) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('phones', {'status': 'sold'},
        where: 'id = ?', whereArgs: [phoneId]);
    await _addHistory(phoneId, 'Sold', 'Phone marked as sold');
    await loadPhones();
  }

  Future<List<PhoneHistoryModel>> getPhoneHistory(int phoneId) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('phone_history',
        where: 'phone_id = ?',
        whereArgs: [phoneId],
        orderBy: 'created_at DESC');
    return result.map((m) => PhoneHistoryModel.fromMap(m)).toList();
  }

  Future<void> addCustomHistory(int phoneId, String action, String description) async {
    await _addHistory(phoneId, action, description);
  }

  Future<void> _addHistory(int phoneId, String action, String description) async {
    final db = await DatabaseHelper.instance.database;
    await db.insert('phone_history', {
      'phone_id': phoneId,
      'action': action,
      'description': description,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  PhoneModel? getPhoneById(int id) {
    try {
      return _phones.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}

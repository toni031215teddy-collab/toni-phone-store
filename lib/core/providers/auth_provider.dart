import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final db = await DatabaseHelper.instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
    );

    _isLoading = false;
    if (result.isNotEmpty) {
      _currentUser = UserModel.fromMap(result.first);
      notifyListeners();
      return true;
    }
    notifyListeners();
    return false;
  }

  Future<bool> register(UserModel user) async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await DatabaseHelper.instance.database;
      final id = await db.insert('users', user.toMap()..remove('id'));
      _currentUser = UserModel.fromMap({...user.toMap(), 'id': id});
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateShopInfo({
    required String shopName,
    required String shopAddress,
    required String shopPhone,
  }) async {
    if (_currentUser == null) return;
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'users',
      {'shop_name': shopName, 'shop_address': shopAddress, 'shop_phone': shopPhone},
      where: 'id = ?',
      whereArgs: [_currentUser!.id],
    );
    _currentUser = UserModel.fromMap({
      ..._currentUser!.toMap(),
      'shop_name': shopName,
      'shop_address': shopAddress,
      'shop_phone': shopPhone,
    });
    notifyListeners();
  }
}

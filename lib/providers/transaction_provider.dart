import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  final List<Transaction> _transactions = [];

  List<Transaction> get transactions => _transactions;

  double get totalBalance {
    return _transactions.fold(
        0, (sum, t) => sum + (t.isIncome ? t.amount : -t.amount));
  }

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('transactions');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _transactions.clear();
      _transactions.addAll(decoded.map((item) => Transaction.fromJson(item)));
      notifyListeners();
    }
  }

  Future<void> saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> encoded =
        _transactions.map((t) => t.toJson()).toList();
    await prefs.setString('transactions', jsonEncode(encoded));
  }

  void addTransaction({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    required bool isIncome,
    required String walletName, // ✅ WAJIB
    String? note,
    bool isSpillBill = false,
  }) {
    _transactions.add(Transaction(
      id: Random().nextInt(10000).toString(),
      description: description,
      amount: amount,
      category: category,
      date: date,
      isIncome: isIncome,
      walletName: walletName, // ✅ DISIMPAN
      note: note,
      isSpillBill: isSpillBill,
    ));
    saveTransactions();
    notifyListeners();
  }

  void updateTransaction({
    required String id,
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    required bool isIncome,
    required String walletName, // ✅ WAJIB
    String? note,
    bool isSpillBill = false,
  }) {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index != -1) {
      _transactions[index] = Transaction(
        id: id,
        description: description,
        amount: amount,
        category: category,
        date: date,
        isIncome: isIncome,
        walletName: walletName, // ✅ DISIMPAN
        note: note,
        isSpillBill: isSpillBill,
      );
      saveTransactions();
      notifyListeners();
    }
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    saveTransactions();
    notifyListeners();
  }
}

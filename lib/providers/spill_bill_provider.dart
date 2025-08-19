import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/spill_bill.dart';
import 'dart:math';
import 'dart:convert';

class SpillBillProvider with ChangeNotifier {
  List<SpillBill> _spillBills = [];
  static const String _spillBillKey = 'spill_bills';

  List<SpillBill> get spillBills => _spillBills;

  SpillBillProvider() {
    _loadSpillBills();
  }

  Future<void> _loadSpillBills() async {
    final prefs = await SharedPreferences.getInstance();
    final String? spillBillsJson = prefs.getString(_spillBillKey);
    if (spillBillsJson != null) {
      final List<dynamic> spillBillsData = jsonDecode(spillBillsJson);
      _spillBills = spillBillsData.map((data) => SpillBill(
        id: data['id'],
        name: data['name'],
        items: (data['items'] as List<dynamic>).map((item) => SpillBillItem(
          id: item['id'],
          title: item['title'],
          amount: item['amount'].toDouble(),
        )).toList(),
      )).toList();
      notifyListeners();
    }
  }

  Future<void> _saveSpillBills() async {
    final prefs = await SharedPreferences.getInstance();
    final spillBillsData = _spillBills.map((spillBill) => {
      'id': spillBill.id,
      'name': spillBill.name,
      'items': spillBill.items.map((item) => {
        'id': item.id,
        'title': item.title,
        'amount': item.amount,
      }).toList(),
    }).toList();
    await prefs.setString(_spillBillKey, jsonEncode(spillBillsData));
  }

  void addSpillBill(String name) {
    _spillBills.add(SpillBill(id: Random().nextInt(10000).toString(), name: name));
    _saveSpillBills();
    notifyListeners();
  }

  void addItem(String spillBillId, String title, double amount) {
    final spillBill = _spillBills.firstWhere((sb) => sb.id == spillBillId, orElse: () => SpillBill(id: '', name: ''));
    if (spillBill.id.isNotEmpty) {
      spillBill.items = List.from(spillBill.items)..add(SpillBillItem(id: Random().nextInt(10000).toString(), title: title, amount: amount));
      _saveSpillBills();
      notifyListeners();
    } else {
      throw Exception('SpillBill not found');
    }
  }

  void editItem(String spillBillId, String itemId, String title, double amount) {
    final spillBill = _spillBills.firstWhere((sb) => sb.id == spillBillId, orElse: () => SpillBill(id: '', name: ''));
    if (spillBill.id.isNotEmpty) {
      final itemIndex = spillBill.items.indexWhere((item) => item.id == itemId);
      if (itemIndex != -1) {
        spillBill.items[itemIndex] = SpillBillItem(id: itemId, title: title, amount: amount);
        _saveSpillBills();
        notifyListeners();
      }
    } else {
      throw Exception('SpillBill or item not found');
    }
  }

  void deleteItem(String spillBillId, String itemId) {
    final spillBill = _spillBills.firstWhere((sb) => sb.id == spillBillId, orElse: () => SpillBill(id: '', name: ''));
    if (spillBill.id.isNotEmpty) {
      spillBill.items.removeWhere((item) => item.id == itemId);
      _saveSpillBills();
      notifyListeners();
    } else {
      throw Exception('SpillBill or item not found');
    }
  }

  void deleteSpillBill(String spillBillId) {
    _spillBills.removeWhere((sb) => sb.id == spillBillId);
    _saveSpillBills();
    notifyListeners();
  }
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/budget_plan.dart';
import 'dart:math';
import 'dart:convert';

class BudgetProvider with ChangeNotifier {
  List<BudgetPlan> _plans = [];
  static const String _budgetKey = 'budget_plans';

  List<BudgetPlan> get plans => _plans;

  BudgetProvider() {
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final String? plansJson = prefs.getString(_budgetKey);
    if (plansJson != null) {
      final List<dynamic> plansData = jsonDecode(plansJson);
      _plans = plansData
          .map((data) => BudgetPlan(
                id: data['id'],
                title: data['title'],
                items: (data['items'] as List<dynamic>)
                    .map((item) => BudgetItem(
                          id: item['id'],
                          description: item['description'],
                          jumlah: item['jumlah'],
                          harga: item['harga'].toDouble(),
                          total: item['total'].toDouble(),
                          isChecked: item['isChecked'],
                        ))
                    .toList(),
              ))
          .toList();
      notifyListeners();
    }
  }

  Future<void> _savePlans() async {
    final prefs = await SharedPreferences.getInstance();
    final plansData = _plans
        .map((plan) => {
              'id': plan.id,
              'title': plan.title,
              'items': plan.items
                  .map((item) => {
                        'id': item.id,
                        'description': item.description,
                        'jumlah': item.jumlah,
                        'harga': item.harga,
                        'total': item.total,
                        'isChecked': item.isChecked,
                      })
                  .toList(),
            })
        .toList();
    await prefs.setString(_budgetKey, jsonEncode(plansData));
  }

  void addPlan(String title) {
    _plans.add(BudgetPlan(
      id: Random().nextInt(10000).toString(),
      title: title,
    ));
    _savePlans();
    notifyListeners();
  }

  void editPlan(String id, String newTitle) {
    final index = _plans.indexWhere((p) => p.id == id);
    if (index != -1) {
      _plans[index] = BudgetPlan(
        id: _plans[index].id,
        title: newTitle,
        items: _plans[index].items,
      );
      _savePlans();
      notifyListeners();
    }
  }

  void addItem(String planId, String description, int jumlah, double harga) {
    final total = jumlah * harga;
    final plan = _plans.firstWhere(
      (p) => p.id == planId,
      orElse: () => BudgetPlan(id: '', title: ''),
    );
    if (plan.id.isNotEmpty) {
      plan.items.add(BudgetItem(
        id: Random().nextInt(10000).toString(),
        description: description,
        jumlah: jumlah,
        harga: harga,
        total: total,
        isChecked: false,
      ));
      _savePlans();
      notifyListeners();
    } else {
      throw Exception('Plan not found');
    }
  }

  void editItem(String planId, String itemId, String description, int jumlah,
      double harga) {
    final total = jumlah * harga;
    final plan = _plans.firstWhere(
      (p) => p.id == planId,
      orElse: () => BudgetPlan(id: '', title: ''),
    );
    if (plan.id.isNotEmpty) {
      final itemIndex = plan.items.indexWhere((i) => i.id == itemId);
      if (itemIndex != -1) {
        plan.items[itemIndex] = BudgetItem(
          id: itemId,
          description: description,
          jumlah: jumlah,
          harga: harga,
          total: total,
          isChecked: plan.items[itemIndex].isChecked,
        );
        _savePlans();
        notifyListeners();
      }
    }
  }

  void toggleItemCheck(String planId, String itemId, bool isChecked) {
    final plan = _plans.firstWhere(
      (p) => p.id == planId,
      orElse: () => BudgetPlan(id: '', title: ''),
    );
    if (plan.id.isNotEmpty) {
      final itemIndex = plan.items.indexWhere((i) => i.id == itemId);
      if (itemIndex != -1) {
        plan.items[itemIndex] = BudgetItem(
          id: itemId,
          description: plan.items[itemIndex].description,
          jumlah: plan.items[itemIndex].jumlah,
          harga: plan.items[itemIndex].harga,
          total: plan.items[itemIndex].total,
          isChecked: isChecked,
        );
        _savePlans();
        notifyListeners();
      }
    }
  }

  void deleteItem(String planId, String itemId) {
    final plan = _plans.firstWhere(
      (p) => p.id == planId,
      orElse: () => BudgetPlan(id: '', title: ''),
    );
    if (plan.id.isNotEmpty) {
      plan.items.removeWhere((i) => i.id == itemId);
      _savePlans();
      notifyListeners();
    }
  }

  void deletePlan(String id) {
    _plans.removeWhere((plan) => plan.id == id);
    _savePlans();
    notifyListeners();
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallet.dart';

class WalletProvider with ChangeNotifier {
  List<Wallet> _wallets = [];

  List<Wallet> get wallets => _wallets;

  WalletProvider() {
    _loadWallets();
  }

  void addWallet(String name) {
    _wallets.add(Wallet(name: name));
    _saveWallets();
    notifyListeners();
  }

  void editWallet(int index, String newName) {
    if (index >= 0 && index < _wallets.length) {
      final old = _wallets[index];
      _wallets[index] = Wallet(
        name: newName,
        balance: old.balance,
        income: old.income,
        expense: old.expense,
      );
      _saveWallets();
      notifyListeners();
    }
  }

  Future<void> _loadWallets() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = prefs.getStringList('wallets') ?? [];
    _wallets = jsonData.map((e) => Wallet.fromJson(json.decode(e))).toList();
    notifyListeners();
  }

  Future<void> _saveWallets() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = _wallets.map((w) => json.encode(w.toJson())).toList();
    await prefs.setStringList('wallets', jsonData);
  }

  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;
  Wallet get selectedWallet =>
      _wallets.isNotEmpty ? _wallets[_selectedIndex] : Wallet(name: 'Default');

  void setSelectedIndex(int index) {
    if (index >= 0 && index < _wallets.length) {
      _selectedIndex = index;
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserSettingsProvider extends ChangeNotifier {
  Color _walletColor = Colors.green;

  Color get walletColor => _walletColor;

  UserSettingsProvider() {
    _loadWalletColor();
  }

  Future<void> setWalletColor(Color color) async {
    _walletColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    prefs.setInt('walletColor', color.value); // simpan value warna (int)
  }

  Future<void> _loadWalletColor() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt('walletColor');

    if (colorValue != null) {
      _walletColor = Color(colorValue);
      notifyListeners();
    }
  }
}

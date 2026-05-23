import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/formatters.dart';

class SettingsProvider extends ChangeNotifier {
  static const _currencyKey = 'currency_symbol';

  String _currencySymbol = '₹';
  String get currencySymbol => _currencySymbol;

  static const List<Map<String, String>> currencies = [
    {'symbol': '₹', 'name': 'Rupee'},
    {'symbol': r'$', 'name': 'Dollar'},
    {'symbol': '€', 'name': 'Euro'},
    {'symbol': '£', 'name': 'Pound'},
    {'symbol': '¥', 'name': 'Yen'},
    {'symbol': '₩', 'name': 'Won'},
  ];

  SettingsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _currencySymbol = prefs.getString(_currencyKey) ?? '₹';
    CurrencyFormatter.updateSymbol(_currencySymbol);
    notifyListeners();
  }

  Future<void> setCurrency(String symbol) async {
    _currencySymbol = symbol;
    CurrencyFormatter.updateSymbol(symbol);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, symbol);
    notifyListeners();
  }
}

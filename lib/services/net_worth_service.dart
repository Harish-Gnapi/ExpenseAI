import 'package:shared_preferences/shared_preferences.dart';

class NetWorthHistory {
  final DateTime date;
  final double amount;

  NetWorthHistory({required this.date, required this.amount});
}

class NetWorthService {
  static double _startingBalance = 20000.0; // Default to 20,000 as requested by the user

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _startingBalance = prefs.getDouble('net_worth_starting_balance') ?? 20000.0;
  }

  static double getStartingBalance() => _startingBalance;

  static Future<void> setStartingBalance(double value) async {
    _startingBalance = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('net_worth_starting_balance', value);
  }

  static List<NetWorthHistory> getMockHistory() {
    final now = DateTime.now();
    return List.generate(6, (i) {
      return NetWorthHistory(
        date: DateTime(now.year, now.month - i, 1),
        amount: _startingBalance + (i * 5000) + (1000 * (6 - i)), // Calculate based on customized balance
      );
    });
  }

  static double getCurrentNetWorth(double incomeTotal, double expenseTotal) {
    return _startingBalance + incomeTotal - expenseTotal;
  }
}

import '../models/category.dart';

/// Conservative local suggestions; unmatched merchants remain unclassified.
class MerchantCategoryMatcher {
  static ExpenseCategory match(String merchant) {
    final normalized = merchant
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .trim();
    if (normalized.isEmpty) return ExpenseCategory.uncategorized;
    const known = {
      'zomato': ExpenseCategory.food,
      'swiggy': ExpenseCategory.food,
      'starbucks': ExpenseCategory.food,
      'dominos': ExpenseCategory.food,
      'uber': ExpenseCategory.transport,
      'ola': ExpenseCategory.transport,
      'rapido': ExpenseCategory.transport,
      'irctc': ExpenseCategory.transport,
      'spotify': ExpenseCategory.entertainment,
      'netflix': ExpenseCategory.entertainment,
      'bookmyshow': ExpenseCategory.entertainment,
      'flipkart': ExpenseCategory.shopping,
      'myntra': ExpenseCategory.shopping,
      'bescom': ExpenseCategory.bills,
      'airtel': ExpenseCategory.bills,
      'apollo pharmacy': ExpenseCategory.health,
      'tata 1mg': ExpenseCategory.health,
    };
    for (final entry in known.entries) {
      if (RegExp('(^| )${RegExp.escape(entry.key)}( |\$)').hasMatch(normalized))
        return entry.value;
    }
    return ExpenseCategory.uncategorized;
  }
}

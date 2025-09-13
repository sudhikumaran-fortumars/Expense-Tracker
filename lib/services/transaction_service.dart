import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';
import '../models/category.dart';

class TransactionService extends ChangeNotifier {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  List<Transaction> _transactions = [];
  List<Category> _categories = [];

  List<Transaction> get transactions => _transactions;
  List<Category> get categories => _categories;

  Future<void> initialize() async {
    await _loadData();
    await _initializeDefaultCategories();
    notifyListeners();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList('transactions') ?? [];
    final categoriesJson = prefs.getStringList('categories') ?? [];

    _transactions = transactionsJson
        .map((json) => Transaction.fromJson(jsonDecode(json)))
        .toList();
    _categories = categoriesJson
        .map((json) => Category.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = _transactions.map((t) => jsonEncode(t.toJson())).toList();
    final categoriesJson = _categories.map((c) => jsonEncode(c.toJson())).toList();

    await prefs.setStringList('transactions', transactionsJson);
    await prefs.setStringList('categories', categoriesJson);
  }

  Future<void> _initializeDefaultCategories() async {
    // Always initialize with default categories to ensure they're available
    _categories = [
        // Income Categories
        Category(id: '1', name: 'Salary', color: const Color(0xFF00C851).value, icon: Icons.account_balance_wallet_rounded, isIncome: true),
        Category(id: '2', name: 'Bonus', color: const Color(0xFF2196F3).value, icon: Icons.stars_rounded, isIncome: true),
        Category(id: '3', name: 'Freelance', color: const Color(0xFF9C27B0).value, icon: Icons.laptop_mac_rounded, isIncome: true),
        Category(id: '4', name: 'Investment', color: const Color(0xFFFF9800).value, icon: Icons.trending_up_rounded, isIncome: true),
        Category(id: '5', name: 'Gift', color: const Color(0xFFE91E63).value, icon: Icons.card_giftcard_rounded, isIncome: true),
        Category(id: '6', name: 'Refund', color: const Color(0xFF4CAF50).value, icon: Icons.reply_rounded, isIncome: true),
        Category(id: '7', name: 'Rental Income', color: const Color(0xFF795548).value, icon: Icons.home_rounded, isIncome: true),
        Category(id: '8', name: 'Side Hustle', color: const Color(0xFF607D8B).value, icon: Icons.work_rounded, isIncome: true),
        Category(id: '9', name: 'Dividends', color: const Color(0xFF4CAF50).value, icon: Icons.attach_money_rounded, isIncome: true),
        Category(id: '10', name: 'Cashback', color: const Color(0xFF00BCD4).value, icon: Icons.redeem_rounded, isIncome: true),
        Category(id: '11', name: 'Other Income', color: const Color(0xFF9E9E9E).value, icon: Icons.add_circle_rounded, isIncome: true),
        
        // Expense Categories
        Category(id: '12', name: 'Food & Dining', color: const Color(0xFFFF5722).value, icon: Icons.restaurant_rounded, isIncome: false),
        Category(id: '13', name: 'Transportation', color: const Color(0xFF3F51B5).value, icon: Icons.directions_car_rounded, isIncome: false),
        Category(id: '14', name: 'Shopping', color: const Color(0xFFE91E63).value, icon: Icons.shopping_bag_rounded, isIncome: false),
        Category(id: '15', name: 'Entertainment', color: const Color(0xFF9C27B0).value, icon: Icons.movie_rounded, isIncome: false),
        Category(id: '16', name: 'Bills & Utilities', color: const Color(0xFF607D8B).value, icon: Icons.receipt_long_rounded, isIncome: false),
        Category(id: '17', name: 'Health & Fitness', color: const Color(0xFFF44336).value, icon: Icons.favorite_rounded, isIncome: false),
        Category(id: '18', name: 'Education', color: const Color(0xFF673AB7).value, icon: Icons.school_rounded, isIncome: false),
        Category(id: '19', name: 'Travel', color: const Color(0xFF00BCD4).value, icon: Icons.flight_rounded, isIncome: false),
        Category(id: '20', name: 'Groceries', color: const Color(0xFF8BC34A).value, icon: Icons.shopping_cart_rounded, isIncome: false),
        Category(id: '21', name: 'Subscriptions', color: const Color(0xFF795548).value, icon: Icons.subscriptions_rounded, isIncome: false),
        Category(id: '22', name: 'Self Care', color: const Color(0xFFE91E63).value, icon: Icons.spa_rounded, isIncome: false),
        Category(id: '23', name: 'Clothing', color: const Color(0xFF9C27B0).value, icon: Icons.checkroom_rounded, isIncome: false),
        Category(id: '24', name: 'Technology', color: const Color(0xFF2196F3).value, icon: Icons.phone_android_rounded, isIncome: false),
        Category(id: '25', name: 'Home & Garden', color: const Color(0xFF8BC34A).value, icon: Icons.home_repair_service_rounded, isIncome: false),
        Category(id: '26', name: 'Insurance', color: const Color(0xFF607D8B).value, icon: Icons.security_rounded, isIncome: false),
        Category(id: '27', name: 'Pet Care', color: const Color(0xFFFF9800).value, icon: Icons.pets_rounded, isIncome: false),
        Category(id: '28', name: 'Hobbies', color: const Color(0xFFE91E63).value, icon: Icons.palette_rounded, isIncome: false),
        Category(id: '29', name: 'Charity', color: const Color(0xFF4CAF50).value, icon: Icons.volunteer_activism_rounded, isIncome: false),
        Category(id: '30', name: 'Taxes', color: const Color(0xFFF44336).value, icon: Icons.account_balance_rounded, isIncome: false),
        Category(id: '31', name: 'Other Expense', color: const Color(0xFF9E9E9E).value, icon: Icons.category_rounded, isIncome: false),
      ];
      await _saveData();
  }

  Future<void> addTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    await _saveData();
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      await _saveData();
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    _transactions.removeWhere((t) => t.id == transactionId);
    await _saveData();
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    _categories.add(category);
    await _saveData();
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      await _saveData();
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    _transactions.removeWhere((t) => t.categoryId == categoryId);
    await _saveData();
    notifyListeners();
  }

  List<Transaction> getTransactionsByUser(String userId) {
    return _transactions.where((t) => t.userId == userId).toList();
  }

  List<Category> getIncomeCategories() {
    return _categories.where((c) => c.isIncome).toList();
  }

  List<Category> getExpenseCategories() {
    return _categories.where((c) => !c.isIncome).toList();
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  double calculateBalance(String userId) {
    final userTransactions = getTransactionsByUser(userId);
    double balance = 0.0;
    
    for (final transaction in userTransactions) {
      if (transaction.type == TransactionType.credit) {
        balance += transaction.amount;
      } else {
        balance -= transaction.amount;
      }
    }
    
    return balance;
  }

  Map<String, double> getCategoryTotals(String userId, TransactionType type) {
    final userTransactions = getTransactionsByUser(userId)
        .where((t) => t.type == type)
        .toList();
    
    final Map<String, double> totals = {};
    
    for (final transaction in userTransactions) {
      totals[transaction.categoryId] = 
          (totals[transaction.categoryId] ?? 0) + transaction.amount;
    }
    
    return totals;
  }

  Future<void> resetCategories() async {
    await _initializeDefaultCategories();
    notifyListeners();
  }
}

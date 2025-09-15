import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/user.dart';

class TransactionService extends ChangeNotifier {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  late Box<Transaction> _transactionBox;
  late Box<Category> _categoryBox;
  String? _currentUserId;

  List<Transaction> get transactions => _getUserTransactions();
  List<Category> get categories => _categoryBox.values.toList();

  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    notifyListeners();
  }

  List<Transaction> _getUserTransactions() {
    if (_currentUserId == null) {
      print('TransactionService: No current user ID set');
      return [];
    }
    final userTransactions = _transactionBox.values
        .where((transaction) => transaction.userId == _currentUserId)
        .toList();
    print('TransactionService: Found ${userTransactions.length} transactions for user $_currentUserId');
    print('TransactionService: All transactions: ${_transactionBox.values.length}');
    return userTransactions;
  }

  Future<void> initialize() async {
    await _openBoxes();
    await _initializeDefaultCategories();
    notifyListeners();
  }

  Future<void> _openBoxes() async {
    _transactionBox = await Hive.openBox<Transaction>('transactions');
    _categoryBox = await Hive.openBox<Category>('categories');
  }

  Future<void> _initializeDefaultCategories() async {
    // Check if categories already exist
    if (_categoryBox.isEmpty) {
      // Income Categories
      final incomeCategories = [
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
      ];
      
      // Expense Categories
      final expenseCategories = [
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
      
      // Add all categories to Hive
      for (final category in [...incomeCategories, ...expenseCategories]) {
        await _categoryBox.put(category.id, category);
      }
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    print('TransactionService: Adding transaction for user: ${transaction.userId}');
    print('TransactionService: Current user ID: $_currentUserId');
    // Ensure the transaction has the current user ID
    final userTransaction = transaction.copyWith(userId: _currentUserId);
    await _transactionBox.put(transaction.id, userTransaction);
    await _transactionBox.flush(); // Force write to disk
    print('TransactionService: Transaction saved with ID: ${transaction.id}');
    notifyListeners();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _transactionBox.put(transaction.id, transaction);
    await _transactionBox.flush(); // Force write to disk
    notifyListeners();
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _transactionBox.delete(transactionId);
    await _transactionBox.flush(); // Force write to disk
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    await _categoryBox.put(category.id, category);
    await _categoryBox.flush(); // Force write to disk
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    await _categoryBox.put(category.id, category);
    await _categoryBox.flush(); // Force write to disk
    notifyListeners();
  }

  Future<void> deleteCategory(String categoryId) async {
    await _categoryBox.delete(categoryId);
    // Also delete transactions with this category
    final transactionsToDelete = _transactionBox.values
        .where((t) => t.categoryId == categoryId)
        .map((t) => t.id)
        .toList();
    for (final id in transactionsToDelete) {
      await _transactionBox.delete(id);
    }
    await _categoryBox.flush(); // Force write to disk
    await _transactionBox.flush(); // Force write to disk
    notifyListeners();
  }

  List<Transaction> getTransactionsByUser(String userId) {
    return _transactionBox.values.where((t) => t.userId == userId).toList();
  }

  // Ensure all data is saved to disk
  Future<void> saveAllData() async {
    await _transactionBox.flush();
    await _categoryBox.flush();
    print('All data saved to disk');
  }

  List<Category> getIncomeCategories() {
    return _categoryBox.values.where((c) => c.isIncome).toList();
  }

  List<Category> getExpenseCategories() {
    return _categoryBox.values.where((c) => !c.isIncome).toList();
  }

  Category? getCategoryById(String id) {
    return _categoryBox.get(id);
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
    await _categoryBox.clear();
    await _initializeDefaultCategories();
    notifyListeners();
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/wallet.dart';
import '../models/transaction.dart';

class WalletProvider extends ChangeNotifier {
  List<Wallet> _wallets = [];
  List<Transaction> _transactions = [];
  List<String> _customCategories = [];

  // Default Categories in Arabic
  final List<String> _defaultCategories = [
    'طعام',
    'مواصلات',
    'فواتير',
    'راتب',
    'عمل حر',
    'تسوق',
    'أخرى',
  ];

  // Filtering states
  String _filterWalletId = 'all';
  String _filterType = 'all'; // 'all', 'income', 'expense'
  String _filterCategory = 'all';
  DateTimeRange? _filterDateRange;

  // Getters
  List<Wallet> get wallets => _wallets;
  List<Transaction> get transactions => _transactions;
  
  List<String> get categories => [..._defaultCategories, ..._customCategories];
  List<String> get customCategories => _customCategories;

  String get filterWalletId => _filterWalletId;
  String get filterType => _filterType;
  String get filterCategory => _filterCategory;
  DateTimeRange? get filterDateRange => _filterDateRange;

  double get totalBalance {
    return _wallets.fold(0.0, (sum, wallet) => sum + wallet.currentBalance);
  }

  WalletProvider() {
    _loadData();
  }

  // Load from SharedPreferences
  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load Custom Categories
      final categoriesJson = prefs.getStringList('custom_categories');
      if (categoriesJson != null) {
        _customCategories = categoriesJson;
      }

      // Load Wallets
      final walletsJson = prefs.getStringList('wallets');
      if (walletsJson != null && walletsJson.isNotEmpty) {
        _wallets = walletsJson
            .map((item) => Wallet.fromJson(json.decode(item) as Map<String, dynamic>))
            .toList();
      } else {
        // Initialize with default 3 wallets if not present
        _wallets = [
          Wallet(
            id: 'cash',
            name: 'كاش',
            initialBalance: 0.0,
            currentBalance: 0.0,
          ),
          Wallet(
            id: 'bank',
            name: 'حساب بنكي',
            initialBalance: 0.0,
            currentBalance: 0.0,
          ),
          Wallet(
            id: 'ewallet',
            name: 'محفظة إلكترونية',
            initialBalance: 0.0,
            currentBalance: 0.0,
          ),
        ];
      }

      // Load Transactions
      final transactionsJson = prefs.getStringList('transactions');
      if (transactionsJson != null) {
        _transactions = transactionsJson
            .map((item) => Transaction.fromJson(json.decode(item) as Map<String, dynamic>))
            .toList();
        // Sort transactions descending by date
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      }

      // Calculate current balances dynamically
      _calculateCurrentBalances();
    } catch (e) {
      debugPrint('Error loading data: $e');
    }
  }

  // Save to SharedPreferences
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Save Wallets
      final walletsList = _wallets.map((w) => json.encode(w.toJson())).toList();
      await prefs.setStringList('wallets', walletsList);

      // Save Transactions
      final transactionsList = _transactions.map((t) => json.encode(t.toJson())).toList();
      await prefs.setStringList('transactions', transactionsList);

      // Save Categories
      await prefs.setStringList('custom_categories', _customCategories);
    } catch (e) {
      debugPrint('Error saving data: $e');
    }
  }

  // Calculate current balances based on initial balances and transactions
  void _calculateCurrentBalances() {
    for (int i = 0; i < _wallets.length; i++) {
      final wallet = _wallets[i];
      double balance = wallet.initialBalance;

      // Filter transactions for this wallet
      final walletTx = _transactions.where((tx) => tx.walletId == wallet.id);

      for (var tx in walletTx) {
        if (tx.type == 'income') {
          balance += tx.amount;
        } else if (tx.type == 'expense') {
          balance -= tx.amount;
        }
      }

      _wallets[i] = wallet.copyWith(currentBalance: balance);
    }
    notifyListeners();
  }

  // Transaction Operations
  Future<void> addTransaction(Transaction tx) async {
    _transactions.add(tx);
    // Sort transactions descending by date
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _calculateCurrentBalances();
    await _saveData();
  }

  Future<void> updateTransaction(Transaction updatedTx) async {
    final index = _transactions.indexWhere((tx) => tx.id == updatedTx.id);
    if (index != -1) {
      _transactions[index] = updatedTx;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      _calculateCurrentBalances();
      await _saveData();
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((tx) => tx.id == id);
    _calculateCurrentBalances();
    await _saveData();
  }

  // Wallet Operations
  Future<void> updateWallet(String id, String newName, double newInitialBalance) async {
    final index = _wallets.indexWhere((w) => w.id == id);
    if (index != -1) {
      _wallets[index] = _wallets[index].copyWith(
        name: newName,
        initialBalance: newInitialBalance,
      );
      _calculateCurrentBalances();
      await _saveData();
    }
  }

  // Custom Category Operations
  Future<void> addCustomCategory(String categoryName) async {
    final name = categoryName.trim();
    if (name.isNotEmpty && !categories.contains(name)) {
      _customCategories.add(name);
      await _saveData();
      notifyListeners();
    }
  }

  // Filters Operations
  void setFilterWalletId(String walletId) {
    _filterWalletId = walletId;
    notifyListeners();
  }

  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setFilterDateRange(DateTimeRange? range) {
    _filterDateRange = range;
    notifyListeners();
  }

  void clearFilters() {
    _filterWalletId = 'all';
    _filterType = 'all';
    _filterCategory = 'all';
    _filterDateRange = null;
    notifyListeners();
  }

  // Filtered List of Transactions
  List<Transaction> get filteredTransactions {
    return _transactions.where((tx) {
      // Wallet Filter
      if (_filterWalletId != 'all' && tx.walletId != _filterWalletId) {
        return false;
      }
      // Type Filter
      if (_filterType != 'all' && tx.type != _filterType) {
        return false;
      }
      // Category Filter
      if (_filterCategory != 'all' && tx.category != _filterCategory) {
        return false;
      }
      // Date Range Filter
      if (_filterDateRange != null) {
        final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
        final startDate = DateTime(_filterDateRange!.start.year, _filterDateRange!.start.month, _filterDateRange!.start.day);
        final endDate = DateTime(_filterDateRange!.end.year, _filterDateRange!.end.month, _filterDateRange!.end.day);
        
        if (txDate.isBefore(startDate) || txDate.isAfter(endDate)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  // Stats Helpers
  double getMonthlyIncome(DateTime date) {
    return _transactions
        .where((tx) =>
            tx.type == 'income' &&
            tx.date.year == date.year &&
            tx.date.month == date.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  double getMonthlyExpense(DateTime date) {
    return _transactions
        .where((tx) =>
            tx.type == 'expense' &&
            tx.date.year == date.year &&
            tx.date.month == date.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  Map<String, double> getMonthlyCategoryBreakdown(DateTime date) {
    final Map<String, double> breakdown = {};
    final monthlyExpenses = _transactions.where((tx) =>
        tx.type == 'expense' &&
        tx.date.year == date.year &&
        tx.date.month == date.month);

    for (var tx in monthlyExpenses) {
      breakdown[tx.category] = (breakdown[tx.category] ?? 0.0) + tx.amount;
    }

    // Sort by amount descending
    final sortedKeys = breakdown.keys.toList()
      ..sort((a, b) => breakdown[b]!.compareTo(breakdown[a]!));

    final Map<String, double> sortedBreakdown = {};
    for (var key in sortedKeys) {
      sortedBreakdown[key] = breakdown[key]!;
    }

    return sortedBreakdown;
  }
}

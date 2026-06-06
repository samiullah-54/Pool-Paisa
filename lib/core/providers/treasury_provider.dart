import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../database/database_service.dart';
import '../models/models.dart';
import '../services/notification_service.dart';

class TreasuryState {
  final List<IncomeSource> incomes;
  final List<Expense> expenses;
  final List<Bill> bills;
  final List<Budget> budgets;
  final List<KametiLedger> kameti;
  final bool isOnboarded;
  final String homeName;

  TreasuryState({
    this.incomes = const [],
    this.expenses = const [],
    this.bills = const [],
    this.budgets = const [],
    this.kameti = const [],
    this.isOnboarded = false,
    this.homeName = 'Pool Paisa',
  });

  TreasuryState copyWith({
    List<IncomeSource>? incomes,
    List<Expense>? expenses,
    List<Bill>? bills,
    List<Budget>? budgets,
    List<KametiLedger>? kameti,
    bool? isOnboarded,
    String? homeName,
  }) {
    return TreasuryState(
      incomes: incomes ?? this.incomes,
      expenses: expenses ?? this.expenses,
      bills: bills ?? this.bills,
      budgets: budgets ?? this.budgets,
      kameti: kameti ?? this.kameti,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      homeName: homeName ?? this.homeName,
    );
  }

  double get totalIncome => incomes.fold(0, (sum, item) => sum + item.amount);
  double get totalExpense => expenses.fold(0, (sum, item) => sum + item.amount);
  
  double get cashBalance {
    final income = incomes.where((i) => i.walletType == 'Cash').fold(0.0, (sum, item) => sum + item.amount);
    final expense = expenses.where((e) => e.walletType == 'Cash').fold(0.0, (sum, item) => sum + item.amount);
    return income - expense;
  }

  double get digitalBalance {
    final income = incomes.where((i) => i.walletType == 'Digital').fold(0.0, (sum, item) => sum + item.amount);
    final expense = expenses.where((e) => e.walletType == 'Digital').fold(0.0, (sum, item) => sum + item.amount);
    return income - expense;
  }

  double get totalBalance => cashBalance + digitalBalance;

  // Analytics Helpers
  List<String> get _survivalCategories => ['Groceries', 'Utilities', 'Rent', 'Education', 'Health', 'Petrol'];
  
  double get survivalExpenses => expenses
    .where((e) => _survivalCategories.contains(e.category))
    .fold(0.0, (sum, e) => sum + e.amount);

  double get flexibleExpenses => expenses
    .where((e) => !_survivalCategories.contains(e.category))
    .fold(0.0, (sum, e) => sum + e.amount);

  double getCategoryTotal(String category) {
    return expenses.where((e) => e.category == category).fold(0.0, (sum, e) => sum + e.amount);
  }

  double getBudgetLimit(String category) {
    try {
      return budgets.firstWhere((b) => b.category == category).amountLimit;
    } catch (_) {
      return 0;
    }
  }
}

class TreasuryNotifier extends Notifier<TreasuryState> {
  @override
  TreasuryState build() {
    // Initial state, then fire refresh async without awaiting in build
    Future.microtask(() => refresh());
    return TreasuryState();
  }

  Future<void> refresh() async {
    final db = await DatabaseService.instance.database;
    
    final incomesData = await db.query('income_sources', orderBy: 'date DESC');
    final expensesData = await db.query('expenses', orderBy: 'date DESC');
    final billsData = await db.query('bills', orderBy: 'date(due_date) ASC');
    final budgetsData = await db.query('budgets');
    final kametiData = await db.query('kameti_ledger', orderBy: 'id ASC');
    final settingsData = await db.query('settings');

    final incomes = incomesData.map((e) => IncomeSource.fromMap(e)).toList();
    final expenses = expensesData.map((e) => Expense.fromMap(e)).toList();
    final bills = billsData.map((e) => Bill.fromMap(e)).toList();
    final budgets = budgetsData.map((e) => Budget.fromMap(e)).toList();
    final kameti = kametiData.map((e) => KametiLedger.fromMap(e)).toList();

    bool isOnboarded = false;
    String homeName = 'Pool Paisa';

    for (var setting in settingsData) {
      if (setting['key'] == 'is_onboarded') {
        isOnboarded = setting['value'] == 'true';
      }
      if (setting['key'] == 'home_name') {
        homeName = setting['value'] as String;
      }
    }

    state = state.copyWith(
      incomes: incomes,
      expenses: expenses,
      bills: bills,
      budgets: budgets,
      kameti: kameti,
      isOnboarded: isOnboarded,
      homeName: homeName,
    );

    checkKametiNotifications();
  }

  Future<void> checkKametiNotifications() async {
    final hasPerm = await NotificationService.instance.hasPermission();
    if (!hasPerm) return;

    final today = DateTime.now();
    if (today.day <= 10) return; // Only notify after the 10th

    final pendingKameties = state.kameti.where((k) => k.status == 'Pending').toList();
    if (pendingKameties.isNotEmpty) {
      final db = await DatabaseService.instance.database;
      final settingsData = await db.query('settings', where: 'key = ?', whereArgs: ['kameti_last_notified_timestamp']);
      
      int lastNotifiedTimestamp = 0;
      if (settingsData.isNotEmpty) {
        lastNotifiedTimestamp = int.tryParse(settingsData.first['value'] as String) ?? 0;
      }
      
      final fiveDaysMs = 5 * 24 * 60 * 60 * 1000;
      if (today.millisecondsSinceEpoch - lastNotifiedTimestamp > fiveDaysMs) {
        await NotificationService.instance.showNotification(
          id: 1,
          title: "⏳ Kameti Installment Pending",
          body: "You have ${pendingKameties.length} Kameti(s) pending. Don't forget to pay!",
        );
        // We use raw insert/replace or update since conflictAlgorithm needs sqflite import.
        final count = await db.update('settings', {'value': today.millisecondsSinceEpoch.toString()}, where: 'key = ?', whereArgs: ['kameti_last_notified_timestamp']);
        if (count == 0) {
          await db.insert('settings', {'key': 'kameti_last_notified_timestamp', 'value': today.millisecondsSinceEpoch.toString()});
        }
      }
    }
  }

  Future<void> addIncome(String title, double amount, String walletType) async {
    final db = await DatabaseService.instance.database;
    await db.insert('income_sources', {
      'title': title,
      'amount': amount,
      'wallet_type': walletType,
      'date': DateTime.now().toIso8601String(),
    });
    await refresh();
  }

  Future<void> addExpense(String title, double amount, String walletType, String category) async {
    final db = await DatabaseService.instance.database;
    await db.insert('expenses', {
      'title': title,
      'amount': amount,
      'category': category,
      'wallet_type': walletType,
      'date': DateTime.now().toIso8601String(),
    });
    await refresh();
  }

  Future<void> addBill(String title, double amount, String dueDate, [String icon = 'receipt']) async {
    final db = await DatabaseService.instance.database;
    await db.insert('bills', {
      'title': title,
      'amount': amount,
      'due_date': dueDate,
      'is_paid': 0,
      'icon': icon,
    });
    await refresh();
  }

  Future<void> markBillPaid(int id, bool isPaid) async {
    final db = await DatabaseService.instance.database;
    await db.update('bills', {'is_paid': isPaid ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
    await refresh();
  }

  // Add Kameti Methods...
  Future<void> addKametiMonth(String kametiName, String startMonthStr, double amount, [int durationMonths = 1]) async {
    final db = await DatabaseService.instance.database;
    
    // Simplistic date parsing for startMonthStr e.g. "Jun 2026"
    // Dart doesn't have an easy "MMM yyyy" built-in parser without intl package, 
    // we'll just insert strings as they come and let UI handle exact formatting.
    // To increment month, we'll just use DateTime...
    
    DateTime start = DateTime.now(); // fallback
    try {
      final parts = startMonthStr.split(' ');
      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final mIndex = months.indexOf(parts[0]);
      final year = int.parse(parts[1]);
      start = DateTime(year, mIndex + 1, 1);
    } catch (_) {}

    final batch = db.batch();
    for (int i = 0; i < durationMonths; i++) {
      final mDate = DateTime(start.year, start.month + i, 1);
      final monthsList = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final monthStr = "${monthsList[mDate.month - 1]} ${mDate.year}";
      
      batch.insert('kameti_ledger', {
        'kameti_name': kametiName,
        'month_year': monthStr,
        'amount': amount,
        'status': 'Pending'
      });
    }
    await batch.commit(noResult: true);
    await refresh();
  }

  Future<void> markKametiPaid(int id, String kametiName, double amount, String walletType) async {
    final db = await DatabaseService.instance.database;
    await db.update('kameti_ledger', {'status': 'Paid'}, where: 'id = ?', whereArgs: [id]);
    await db.insert('expenses', {
      'title': 'Kameti Payment: $kametiName',
      'amount': amount,
      'category': 'Kameti',
      'wallet_type': walletType,
      'date': DateTime.now().toIso8601String(),
    });
    await refresh();
  }

  Future<void> rolloverToNextMonth() async {
    final db = await DatabaseService.instance.database;
    final currentCash = state.cashBalance;
    final currentDigital = state.digitalBalance;

    final batch = db.batch();
    
    // Clear current month's transactions
    batch.delete('income_sources');
    batch.delete('expenses');

    // Carry forward remaining balances
    final dateStr = DateTime.now().toIso8601String();
    if (currentCash > 0) {
      batch.insert('income_sources', {
        'title': 'Balance Rollover',
        'amount': currentCash,
        'wallet_type': 'Cash',
        'date': dateStr,
      });
    }
    if (currentDigital > 0) {
      batch.insert('income_sources', {
        'title': 'Balance Rollover',
        'amount': currentDigital,
        'wallet_type': 'Digital',
        'date': dateStr,
      });
    }

    await batch.commit(noResult: true);
    await refresh();
  }
}

final treasuryProvider = NotifierProvider<TreasuryNotifier, TreasuryState>(() {
  return TreasuryNotifier();
});

class IncomeSource {
  final int? id;
  final String title;
  final double amount;
  final String walletType; // 'Cash' | 'Digital'
  final String date;

  IncomeSource({
    this.id,
    required this.title,
    required this.amount,
    required this.walletType,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'wallet_type': walletType,
      'date': date,
    };
  }

  factory IncomeSource.fromMap(Map<String, dynamic> map) {
    return IncomeSource(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      walletType: map['wallet_type'],
      date: map['date'],
    );
  }
}

class Expense {
  final int? id;
  final String title;
  final double amount;
  final String category;
  final String walletType; // 'Cash' | 'Digital'
  final String date;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.walletType,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'wallet_type': walletType,
      'date': date,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      category: map['category'],
      walletType: map['wallet_type'],
      date: map['date'],
    );
  }
}

class KametiLedger {
  final int? id;
  final String monthYear;
  final double amount;
  final String status; // 'Paid' | 'Pending'
  final String kametiName;

  KametiLedger({
    this.id,
    required this.monthYear,
    required this.amount,
    required this.status,
    this.kametiName = 'Main Kameti',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'month_year': monthYear,
      'amount': amount,
      'status': status,
      'kameti_name': kametiName,
    };
  }

  factory KametiLedger.fromMap(Map<String, dynamic> map) {
    return KametiLedger(
      id: map['id'],
      monthYear: map['month_year'],
      amount: map['amount'],
      status: map['status'],
      kametiName: map['kameti_name'] ?? 'Main Kameti',
    );
  }
}

class Bill {
  final int? id;
  final String title;
  final double amount;
  final String dueDate;
  final bool isPaid;
  final String icon;

  Bill({
    this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    this.isPaid = false,
    this.icon = 'receipt',
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'due_date': dueDate,
      'is_paid': isPaid ? 1 : 0,
      'icon': icon,
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      dueDate: map['due_date'],
      isPaid: map['is_paid'] == 1,
      icon: map['icon'],
    );
  }
}

class Budget {
  final int? id;
  final String category;
  final double amountLimit;

  Budget({
    this.id,
    required this.category,
    required this.amountLimit,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'category': category,
      'amount_limit': amountLimit,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      category: map['category'],
      amountLimit: map['amount_limit'],
    );
  }
}

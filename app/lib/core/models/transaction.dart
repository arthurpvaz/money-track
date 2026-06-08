import 'account.dart';
import 'category.dart';

class Transaction {
  final int id;
  final double amount;
  final String type;
  final DateTime date;
  final String description;
  final int accountId;
  final Account? account;
  final int categoryId;
  final Category? category;
  final String paymentMethod;

  const Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.date,
    required this.description,
    required this.accountId,
    this.account,
    required this.categoryId,
    this.category,
    required this.paymentMethod,
  });

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as int,
        amount: (json['amount'] as num).toDouble(),
        type: json['type'] as String,
        date: DateTime.parse(json['date'] as String),
        description: json['description'] as String? ?? '',
        accountId: json['account_id'] as int,
        account: json['account'] != null ? Account.fromJson(json['account'] as Map<String, dynamic>) : null,
        categoryId: json['category_id'] as int,
        category: json['category'] != null ? Category.fromJson(json['category'] as Map<String, dynamic>) : null,
        paymentMethod: json['payment_method'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'type': type,
        'date': '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
        'description': description,
        'account_id': accountId,
        'category_id': categoryId,
        'payment_method': paymentMethod,
      };

  static String paymentMethodLabel(String method) {
    switch (method) {
      case 'debit':
        return 'Débito';
      case 'credit':
        return 'Crédito';
      case 'pix':
        return 'Pix';
      case 'cash':
        return 'Dinheiro';
      default:
        return method;
    }
  }
}

class MonthlySummary {
  final double totalIncome;
  final double totalExpenses;
  final double balance;

  const MonthlySummary({
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) => MonthlySummary(
        totalIncome: (json['total_income'] as num).toDouble(),
        totalExpenses: (json['total_expenses'] as num).toDouble(),
        balance: (json['balance'] as num).toDouble(),
      );

  factory MonthlySummary.empty() => const MonthlySummary(
        totalIncome: 0,
        totalExpenses: 0,
        balance: 0,
      );
}

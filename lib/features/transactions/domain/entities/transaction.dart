import 'package:equatable/equatable.dart';
import 'package:mis_finanzas/core/constants/currencies.dart';

enum TransactionType { income, expense, exchange }

enum PaymentMethod { cash, digital }

/// Core domain entity representing a financial transaction.
class Transaction extends Equatable {
  final String id;
  final String description;
  final double amount;
  final String currency;
  final TransactionType type;
  final PaymentMethod paymentMethod;
  final String? categoryId; // null for exchange transactions
  final DateTime date;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Only set when [type] is [TransactionType.exchange].
  final String? toCurrency;

  /// Only set when [type] is [TransactionType.exchange].
  final double? toAmount;

  /// Only set for salary (cat-salary) income transactions.
  final String? employerId;

  /// Only set for exchange transactions — links to an ExchangeAgent.
  final String? agentId;

  const Transaction({
    required this.id,
    required this.description,
    required this.amount,
    this.currency = kDefaultCurrency,
    required this.type,
    this.paymentMethod = PaymentMethod.cash,
    this.categoryId,
    required this.date,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.toCurrency,
    this.toAmount,
    this.employerId,
    this.agentId,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
  bool get isExchange => type == TransactionType.exchange;

  /// Returns the symbol of the transaction currency (e.g. "$", "€").
  String get currencySymbol => symbolFor(currency);

  Transaction copyWith({
    String? id,
    String? description,
    double? amount,
    String? currency,
    TransactionType? type,
    PaymentMethod? paymentMethod,
    String? categoryId,
    DateTime? date,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? toCurrency,
    double? toAmount,
    String? employerId,
    String? agentId,
  }) {
    return Transaction(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      toCurrency: toCurrency ?? this.toCurrency,
      toAmount: toAmount ?? this.toAmount,
      employerId: employerId ?? this.employerId,
      agentId: agentId ?? this.agentId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        description,
        amount,
        currency,
        type,
        paymentMethod,
        categoryId,
        date,
        notes,
        createdAt,
        updatedAt,
        toCurrency,
        toAmount,
        employerId,
        agentId,
      ];
}

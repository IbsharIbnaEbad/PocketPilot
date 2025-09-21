import 'package:hive/hive.dart';

part 'transaction.g.dart';

// @HiveType(typeId: 0)
// class Transaction {
//   @HiveField(0)
//   final String id;
//   @HiveField(1)
//   final String userId;
//   @HiveField(2)
//   final String type;  // 'expense' or 'income'
//   @HiveField(3)
//   final String category;
//   @HiveField(4)
//   final double amount;
//   @HiveField(5)
//   final DateTime date;
//   @HiveField(6)
//   final String description;
//   @HiveField(7)
//   final bool recurring;
//   @HiveField(8)
//   final String frequency;  // 'weekly', 'monthly'
//   @HiveField(9)
//   final String currency;
//   @HiveField(10)
//   final String? receiptUrl;
//
//   Transaction({
//     required this.id,
//     required this.userId,
//     required this.type,
//     required this.category,
//     required this.amount,
//     required this.date,
//     required this.description,
//     this.recurring = false,
//     this.frequency = '',
//     this.currency = 'USD',
//
//     this.receiptUrl,
//   });
//
//   Map<String, dynamic> toMap() => {
//     'id': id,
//     'user_id': userId,
//     'type': type,
//     'category': category,
//     'amount': amount,
//     'date': date.toIso8601String(),
//     'description': description,
//     'recurring': recurring,
//     'frequency': frequency,
//     'currency': currency,
//     'receipt_url': receiptUrl,
//   };
//
//   factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
//     id: map['id'],
//     userId: map['user_id'],
//     type: map['type'],
//     category: map['category'],
//     amount: (map['amount'] as num).toDouble(),
//     date: DateTime.parse(map['date']),
//     description: map['description'],
//     recurring: map['recurring'] ?? false,
//     frequency: map['frequency'] ?? '',
//     currency: map['currency'] ?? 'USD',
//     receiptUrl: map['receipt_url'],
//   );
// }

@HiveType(typeId: 0)
class Transaction {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String userId;
  @HiveField(2)
  final String type; // 'expense' or 'income'
  @HiveField(3)
  final String category;
  @HiveField(4)
  final double amount;
  @HiveField(5)
  final DateTime date;
  @HiveField(6)
  final String description;
  @HiveField(7)
  final bool recurring;
  @HiveField(8)
  final String frequency; // 'weekly', 'monthly'
  @HiveField(9)
  final String currency;
  @HiveField(10)
  final String? receiptUrl;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.category,
    required this.amount,
    required this.date,
    required this.description,
    this.recurring = false,
    this.frequency = '',
    this.currency = 'USD',
    this.receiptUrl,
  });

  // Convert to Map for Supabase
  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'type': type,
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
    'description': description,
    'recurring': recurring,
    'frequency': frequency,
    'currency': currency,
    'receipt_url': receiptUrl,
  };

  // Factory method to create from Map
  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
    id: map['id'],
    userId: map['user_id'],
    type: map['type'],
    category: map['category'],
    amount: (map['amount'] as num).toDouble(),
    date: DateTime.parse(map['date']),
    description: map['description'],
    recurring: map['recurring'] ?? false,
    frequency: map['frequency'] ?? '',
    currency: map['currency'] ?? 'USD',
    receiptUrl: map['receipt_url'],
  );

  // Add copyWith method
  Transaction copyWith({
    String? id,
    String? userId,
    String? type,
    String? category,
    double? amount,
    DateTime? date,
    String? description,
    bool? recurring,
    String? frequency,
    String? currency,
    String? receiptUrl,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      recurring: recurring ?? this.recurring,
      frequency: frequency ?? this.frequency,
      currency: currency ?? this.currency,
      receiptUrl: receiptUrl ?? this.receiptUrl,
    );
  }
}
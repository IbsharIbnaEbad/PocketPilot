class Budget {
  final String id;
  final String userId;
  final String category;
  final double amount;
  final String period;  // 'monthly'

  Budget({required this.id, required this.userId, required this.category, required this.amount, this.period = 'monthly'});

// toMap/fromMap similar
}
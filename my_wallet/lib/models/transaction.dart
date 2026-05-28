class Transaction {
  final String id;
  final String type; // 'income' or 'expense'
  final double amount;
  final String description;
  final String category;
  final DateTime date;
  final String walletId;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
    required this.walletId,
  });

  Transaction copyWith({
    String? type,
    double? amount,
    String? description,
    String? category,
    DateTime? date,
    String? walletId,
  }) {
    return Transaction(
      id: id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      category: category ?? this.category,
      date: date ?? this.date,
      walletId: walletId ?? this.walletId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'description': description,
      'category': category,
      'date': date.toIso8601String(),
      'walletId': walletId,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      walletId: json['walletId'] as String,
    );
  }
}

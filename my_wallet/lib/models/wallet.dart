class Wallet {
  final String id;
  final String name;
  final double initialBalance;
  final double currentBalance;

  Wallet({
    required this.id,
    required this.name,
    required this.initialBalance,
    required this.currentBalance,
  });

  Wallet copyWith({
    String? name,
    double? initialBalance,
    double? currentBalance,
  }) {
    return Wallet(
      id: id,
      name: name ?? this.name,
      initialBalance: initialBalance ?? this.initialBalance,
      currentBalance: currentBalance ?? this.currentBalance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'initialBalance': initialBalance,
      'currentBalance': currentBalance,
    };
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      name: json['name'] as String,
      initialBalance: (json['initialBalance'] as num).toDouble(),
      currentBalance: (json['currentBalance'] as num).toDouble(),
    );
  }
}

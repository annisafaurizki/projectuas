class Wallet {
  final String name;
  final double balance;
  final double income;
  final double expense;

  Wallet({
    required this.name,
    this.balance = 0.0,
    this.income = 0.0,
    this.expense = 0.0,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      name: json['name'],
      balance: json['balance'] ?? 0.0,
      income: json['income'] ?? 0.0,
      expense: json['expense'] ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'balance': balance,
      'income': income,
      'expense': expense,
    };
  }
}

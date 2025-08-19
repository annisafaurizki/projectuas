class Transaction {
  final String id;
  final String description;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;
  final String? note;
  final bool isSpillBill;
  final String walletName; // ⬅️ DITAMBAHKAN

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    required this.walletName, // ⬅️ DITAMBAHKAN
    this.note,
    this.isSpillBill = false,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      description: json['description'],
      amount: json['amount'],
      category: json['category'],
      date: DateTime.parse(json['date']),
      isIncome: json['isIncome'],
      walletName: json['walletName'] ?? 'Default Wallet', // ⬅️ DITAMBAHKAN
      note: json['note'],
      isSpillBill: json['isSpillBill'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'isIncome': isIncome,
      'walletName': walletName, // ⬅️ DITAMBAHKAN
      'note': note,
      'isSpillBill': isSpillBill,
    };
  }
}

class SpillBillItem {
  final String id;
  String title;
  double amount;

  SpillBillItem({required this.id, required this.title, required this.amount});
}

class SpillBill {
  final String id;
  final String name;
  List<SpillBillItem> items; // Mutable list

  SpillBill({required this.id, required this.name, this.items = const []});

  double get totalAmount => items.fold(0, (sum, item) => sum + item.amount);
}
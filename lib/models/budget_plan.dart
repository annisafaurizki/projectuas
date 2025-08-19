class BudgetItem {
  final String id;
  String description;
  int jumlah; // Ditambahkan untuk menyimpan jumlah
  double harga; // Ganti nama dari amount menjadi harga untuk konsistensi
  double total; // Ditambahkan untuk menyimpan total (jumlah * harga)
  bool isChecked;

  BudgetItem({
    required this.id,
    required this.description,
    required this.jumlah,
    required this.harga,
    required this.total,
    this.isChecked = false,
  });
}

class BudgetPlan {
  final String id;
  final String title;
  List<BudgetItem> items;

  BudgetPlan({required this.id, required this.title, List<BudgetItem>? items})
      : items = items ?? [];

  double get totalAmount => items.fold(0, (sum, item) => sum + item.total);
  double get totalRemaining => items.where((item) => !item.isChecked).fold(0, (sum, item) => sum + item.total);
  double get totalSpent => items.where((item) => item.isChecked).fold(0, (sum, item) => sum + item.total);
}
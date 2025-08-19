import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_iconly/flutter_iconly.dart';

import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../models/transaction.dart';
import '../widgets/wallet_card.dart';
import '../widgets/transaction_tile.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 1;
  late PageController _pageController;
  String _selectedMonth = DateFormat('MMMM yyyy').format(DateTime.now());
  List<String> _months = [];

  Map<String, double> _expenseCategories = {
    'Transport': 0,
    'Food and Beverage': 0,
    'Cinema': 0,
    'Shopping': 0,
    'Lainnya': 0,
  };

  Map<String, double> _incomeCategories = {
    'Gaji': 0,
    'Bonus': 0,
    'Lainnya': 0,
  };

  @override
  void initState() {
    super.initState();
    _generateMonths();
    _pageController = PageController(initialPage: _selectedTab);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateCategories();
    });
  }

  void _generateMonths() {
    final now = DateTime.now();
    for (int i = 0; i < 12; i++) {
      _months.add(
          DateFormat('MMMM yyyy').format(DateTime(now.year, now.month - i)));
    }
  }

  List<Transaction> _filterTransactions(
      List<Transaction> transactions, String walletName) {
    final selectedDate = DateFormat('MMMM yyyy').parse(_selectedMonth);
    return transactions
        .where((t) =>
            t.date.month == selectedDate.month &&
            t.date.year == selectedDate.year &&
            t.walletName == walletName)
        .toList();
  }

  void _calculateCategories() {
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final walletProvider = Provider.of<WalletProvider>(context, listen: false);

    if (walletProvider.wallets.isEmpty) return;

    final selectedWallet = walletProvider.selectedWallet;
    final transactions =
        _filterTransactions(txProvider.transactions, selectedWallet.name);

    _expenseCategories.updateAll((key, value) => 0);
    _incomeCategories.updateAll((key, value) => 0);

    for (var t in transactions) {
      if (t.isIncome) {
        _incomeCategories[t.category] =
            (_incomeCategories[t.category] ?? 0) + t.amount;
      } else {
        _expenseCategories[t.category] =
            (_expenseCategories[t.category] ?? 0) + t.amount;
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    if (walletProvider.wallets.isEmpty) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: const Center(child: Text("Belum ada wallet")),
        floatingActionButton: FloatingActionButton(
          onPressed: _addWalletDialog,
          child: const Icon(Icons.add),
        ),
      );
    }

    final selectedWallet = walletProvider.selectedWallet;
    final filteredTransactions =
        _filterTransactions(txProvider.transactions, selectedWallet.name);
    final incomeTx = filteredTransactions.where((t) => t.isIncome).toList();
    final expenseTx = filteredTransactions.where((t) => !t.isIncome).toList();
    final othersTx = txProvider.transactions
        .where((t) => !filteredTransactions.contains(t))
        .toList();
    final totalIncome = incomeTx.fold(0.0, (sum, item) => sum + item.amount);
    final totalExpense = expenseTx.fold(0.0, (sum, item) => sum + item.amount);
    final totalBalance = totalIncome - totalExpense;

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<int>(
                value: walletProvider.selectedIndex,
                decoration: const InputDecoration(
                  labelText: 'Pilih Wallet',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  border: OutlineInputBorder(),
                ),
                items: walletProvider.wallets.asMap().entries.map((entry) {
                  return DropdownMenuItem<int>(
                    value: entry.key,
                    child: Text(entry.value.name),
                  );
                }).toList(),
                onChanged: (index) {
                  walletProvider.setSelectedIndex(index!);
                  _calculateCategories();
                },
              ),
            ),
            WalletCard(
              name: selectedWallet.name,
              income: totalIncome,
              expense: totalExpense,
              balance: totalBalance,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildTabButton('Pemasukan', 0),
                      const SizedBox(width: 8),
                      _buildTabButton('Pengeluaran', 1),
                    ],
                  ),
                  DropdownButton<String>(
                    value: _selectedMonth,
                    items: _months.map((month) {
                      return DropdownMenuItem<String>(
                        value: month,
                        child: Text(month,
                            style: const TextStyle(fontFamily: 'ComicNeue')),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedMonth = value!;
                        _calculateCategories();
                      });
                    },
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 420,
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _selectedTab = index),
                children: [
                  _buildPieChartSection(_incomeCategories, isIncome: true),
                  _buildPieChartSection(_expenseCategories, isIncome: false),
                ],
              ),
            ),
            _buildTransactionList(incomeTx, expenseTx, othersTx),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addWalletDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      elevation: 0,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      title: const Text(
        'Catatan Keuangan',
        style: TextStyle(
          fontFamily: 'ComicNeue',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  void _addWalletDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Wallet'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Nama wallet'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Provider.of<WalletProvider>(context, listen: false)
                    .addWallet(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return ElevatedButton(
      onPressed: () {
        _pageController.animateToPage(index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut);
        setState(() => _selectedTab = index);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
        foregroundColor: isSelected ? Colors.white : Colors.black,
      ),
      child: Text(label, style: const TextStyle(fontFamily: 'ComicNeue')),
    );
  }

  Widget _buildPieChartSection(Map<String, double> categories,
      {bool isIncome = false}) {
    if (categories.values.every((v) => v == 0)) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
            child: Text('Tidak ada data',
                style: TextStyle(fontFamily: 'ComicNeue'))),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 300,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PieChart(
              PieChartData(
                sections: categories.entries
                    .map((entry) {
                      final total = categories.values.reduce((a, b) => a + b);
                      final percent =
                          total > 0 ? (entry.value / total) * 100 : 0;
                      return PieChartSectionData(
                        value: entry.value,
                        title: '${entry.key}\n${percent.toStringAsFixed(1)}%',
                        color: _getCategoryColor(entry.key, isIncome),
                        radius: 80,
                        titleStyle: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'ComicNeue',
                            color: Colors.white),
                      );
                    })
                    .where((s) => s.value! > 0)
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionList(List<Transaction> income,
      List<Transaction> expense, List<Transaction> others) {
    final current = _selectedTab == 0 ? income : expense;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (current.isEmpty)
            Text(
              _selectedTab == 0
                  ? 'Tidak ada pemasukan'
                  : 'Tidak ada pengeluaran',
              style: const TextStyle(fontFamily: 'ComicNeue'),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: current.length,
              itemBuilder: (context, index) =>
                  TransactionTile(transaction: current[index]),
            ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category, bool isIncome) {
    if (isIncome) {
      return {
            'Gaji': Colors.green,
            'Bonus': Colors.teal,
            'Lainnya': Colors.lightGreen,
          }[category] ??
          Colors.grey;
    } else {
      return {
            'Transport': Colors.green,
            'Food and Beverage': Colors.blue,
            'Cinema': Colors.red,
            'Shopping': Colors.orange,
            'Lainnya': Colors.pink,
          }[category] ??
          Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category, bool isIncome) {
    if (isIncome) {
      return {
            'Gaji': Icons.work,
            'Bonus': Icons.card_giftcard,
            'Lainnya': IconlyLight.activity,
          }[category] ??
          Icons.attach_money;
    } else {
      return {
            'Transport': Icons.directions_car,
            'Food and Beverage': Icons.food_bank,
            'Cinema': IconlyLight.ticket,
            'Shopping': IconlyLight.bag2,
            'Lainnya': IconlyLight.activity,
          }[category] ??
          Icons.money_off;
    }
  }
}

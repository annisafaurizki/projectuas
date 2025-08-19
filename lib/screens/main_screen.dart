import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'transactions_screen.dart';
import 'spill_bill_screen.dart';
import 'budget_planner_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const TransactionScreen(),
    const SpillBillScreen(),
    const BudgetPlannerScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar dihapus
      body: Column(
        children: [
          Expanded(child: _screens[_selectedIndex]),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text(
              '© Danang Abu Hafid | Project UAS UBSI',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontFamily: 'ComicNeue',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[700],
        unselectedItemColor: Colors.grey[600],
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Transaksi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt),
            label: 'Spill Bill',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Planner',
          ),
        ],
      ),
    );
  }
}

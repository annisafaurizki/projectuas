import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../models/budget_plan.dart';
import 'add_budget_plan_screen.dart';
import 'add_budget_item_screen.dart';

class BudgetPlannerScreen extends StatelessWidget {
  const BudgetPlannerScreen({super.key});

  void showDeleteConfirmationDialog({
    required BuildContext context,
    required String title,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus',
            style: TextStyle(fontFamily: 'ComicNeue')),
        content: Text('Yakin ingin menghapus rencana "$title"?',
            style: const TextStyle(fontFamily: 'ComicNeue')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child:
                const Text('Batal', style: TextStyle(fontFamily: 'ComicNeue')),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            child: const Text('Hapus',
                style: TextStyle(color: Colors.red, fontFamily: 'ComicNeue')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context);

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.green[400],
            child: const Center(
              child: Text(
                'Planner',
                style: TextStyle(
                  fontFamily: 'ComicNeue',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: budgetProvider.plans.length,
              itemBuilder: (context, index) {
                final plan = budgetProvider.plans[index];
                return ListTile(
                  title: Text(plan.title,
                      style: const TextStyle(fontFamily: 'ComicNeue')),
                  subtitle: Text(
                    'Tersisa: Rp ${plan.totalRemaining.toStringAsFixed(0)} | Terpakai: Rp ${plan.totalSpent.toStringAsFixed(0)}',
                    style: const TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  onTap: () {
                    try {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AddBudgetItemScreen(planId: plan.id),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Gagal membuka rencana: $e',
                                style:
                                    const TextStyle(fontFamily: 'ComicNeue'))),
                      );
                    }
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          try {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddBudgetPlanScreen(
                                    plan:
                                        plan), // pastikan screen ini menerima argumen "plan"
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Gagal membuka form edit: $e',
                                      style: const TextStyle(
                                          fontFamily: 'ComicNeue'))),
                            );
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDeleteConfirmationDialog(
                            context: context,
                            title: plan.title,
                            onConfirm: () {
                              budgetProvider.deletePlan(plan.id);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          try {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AddBudgetPlanScreen()),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                  content: Text('Gagal membuka form: $e',
                      style: const TextStyle(fontFamily: 'ComicNeue'))),
            );
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

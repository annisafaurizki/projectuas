import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    IconData categoryIcon;
    Color iconColor =
        transaction.isIncome ? Colors.green[600]! : Colors.red[400]!;
    switch (transaction.category) {
      case 'Transport':
        categoryIcon = Icons.directions_car;
        break;
      case 'Food and Beverage':
        categoryIcon = Icons.food_bank;
        break;
      case 'Cinema':
        categoryIcon = IconlyLight.ticket;
        break;
      case 'Shopping':
        categoryIcon = IconlyLight.bag2;
        break;
      default:
        categoryIcon = IconlyLight.activity;
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            transaction.isIncome ? Colors.green[100] : Colors.red[100],
        child: Icon(categoryIcon, color: iconColor),
      ),
      title: Text(transaction.description,
          style: const TextStyle(fontFamily: 'ComicNeue')),
      subtitle: Text(
        '${transaction.category} • ${DateFormat('EEEE, d MMMM yyyy').format(transaction.date)}',
        style: const TextStyle(color: Colors.black54, fontFamily: 'ComicNeue'),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${transaction.isIncome ? '+' : '-'}Rp ${transaction.amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.bold,
              fontFamily: 'ComicNeue',
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      AddTransactionScreen(transaction: transaction),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
            onPressed: () {
              _showDeleteConfirmationDialog(context, transaction);
            },
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(
      BuildContext context, Transaction transaction) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content:
              const Text('Apakah Anda yakin ingin menghapus transaksi ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Provider.of<TransactionProvider>(context, listen: false)
                    .deleteTransaction(transaction.id);
                Navigator.of(context).pop();
              },
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

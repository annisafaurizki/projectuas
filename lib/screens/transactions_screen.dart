import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final transactionProvider = Provider.of<TransactionProvider>(context);
    final walletProvider = Provider.of<WalletProvider>(context);

    final selectedWallet = walletProvider.selectedWallet;
    final walletTransactions = transactionProvider.transactions
        .where((tx) => tx.walletName == selectedWallet.name)
        .toList();

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.green[400],
            child: const Center(
              child: Text(
                'Transaksi',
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
            child: walletTransactions.isEmpty
                ? const Center(
                    child: Text('Belum ada transaksi',
                        style: TextStyle(fontFamily: 'ComicNeue')))
                : ListView.builder(
                    itemCount: walletTransactions.length,
                    itemBuilder: (context, index) {
                      return TransactionTile(
                          transaction: walletTransactions[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

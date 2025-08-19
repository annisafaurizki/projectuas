import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';

class WalletList extends StatelessWidget {
  const WalletList({super.key});

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Daftar Wallet:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        ...walletProvider.wallets.asMap().entries.map((entry) {
          final index = entry.key;
          final wallet = entry.value;

          return ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: Text(wallet.name),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                _editWalletDialog(context, index, wallet.name);
              },
            ),
          );
        }).toList(),
        const SizedBox(height: 8),
        Center(
          child: ElevatedButton.icon(
            onPressed: () => _addWalletDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Wallet'),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _addWalletDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tambah Wallet'),
        content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Nama wallet')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  Provider.of<WalletProvider>(context, listen: false)
                      .addWallet(controller.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan')),
        ],
      ),
    );
  }

  void _editWalletDialog(BuildContext context, int index, String oldName) {
    final controller = TextEditingController(text: oldName);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Wallet'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  Provider.of<WalletProvider>(context, listen: false)
                      .editWallet(index, controller.text.trim());
                  Navigator.pop(context);
                }
              },
              child: const Text('Simpan')),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/spill_bill_provider.dart';
import '../models/spill_bill.dart';

class SpillBillScreen extends StatelessWidget {
  const SpillBillScreen({super.key});

  void showAddNameDialog(BuildContext parentContext) {
    final nameController = TextEditingController();
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Masukkan Nama',
              style: TextStyle(fontFamily: 'ComicNeue')),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nama',
              labelStyle: TextStyle(fontFamily: 'ComicNeue'),
            ),
            style: const TextStyle(fontFamily: 'ComicNeue'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  try {
                    Provider.of<SpillBillProvider>(parentContext, listen: false)
                        .addSpillBill(name);
                    Navigator.pop(dialogContext);
                  } catch (e) {
                    ScaffoldMessenger.of(parentContext).showSnackBar(
                      SnackBar(
                          content: Text('Gagal menambah nama: $e',
                              style: const TextStyle(fontFamily: 'ComicNeue'))),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                        content: Text('Nama tidak boleh kosong!',
                            style: TextStyle(fontFamily: 'ComicNeue'))),
                  );
                }
              },
              child: const Text('Simpan',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
          ],
        );
      },
    );
  }

  void showAddItemDialog(BuildContext parentContext, String spillBillId) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Keperluan',
              style: TextStyle(fontFamily: 'ComicNeue')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Keperluan',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                ),
                style: const TextStyle(fontFamily: 'ComicNeue'),
              ),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                ),
                style: const TextStyle(fontFamily: 'ComicNeue'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
            TextButton(
              onPressed: () {
                final title = titleController.text.trim();
                final amountText = amountController.text.trim();
                final amount = double.tryParse(amountText);

                if (title.isEmpty) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                        content: Text('Judul keperluan tidak boleh kosong!',
                            style: TextStyle(fontFamily: 'ComicNeue'))),
                  );
                  return;
                }
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Harga harus berupa angka yang valid dan lebih dari 0!',
                            style: TextStyle(fontFamily: 'ComicNeue'))),
                  );
                  return;
                }

                try {
                  Provider.of<SpillBillProvider>(parentContext, listen: false)
                      .addItem(spillBillId, title, amount);
                  Navigator.pop(dialogContext);
                } catch (e) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                        content: Text('Gagal menambah keperluan: $e',
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                  );
                }
              },
              child: const Text('Simpan',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
          ],
        );
      },
    );
  }

  void showEditItemDialog(
      BuildContext parentContext, String spillBillId, SpillBillItem item) {
    final titleController = TextEditingController(text: item.title);
    final amountController =
        TextEditingController(text: item.amount.toString());
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Keperluan',
              style: TextStyle(fontFamily: 'ComicNeue')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Keperluan',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                ),
                style: const TextStyle(fontFamily: 'ComicNeue'),
              ),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: 'Harga (Rp)',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                ),
                style: const TextStyle(fontFamily: 'ComicNeue'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
            TextButton(
              onPressed: () {
                final title = titleController.text.trim();
                final amountText = amountController.text.trim();
                final amount = double.tryParse(amountText);

                if (title.isEmpty) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                        content: Text('Judul keperluan tidak boleh kosong!',
                            style: TextStyle(fontFamily: 'ComicNeue'))),
                  );
                  return;
                }
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Harga harus berupa angka yang valid dan lebih dari 0!',
                            style: TextStyle(fontFamily: 'ComicNeue'))),
                  );
                  return;
                }

                try {
                  Provider.of<SpillBillProvider>(parentContext, listen: false)
                      .editItem(spillBillId, item.id, title, amount);
                  Navigator.pop(dialogContext);
                } catch (e) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(
                        content: Text('Gagal mengedit keperluan: $e',
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                  );
                }
              },
              child: const Text('Simpan',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
          ],
        );
      },
    );
  }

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
        content: Text('Yakin ingin menghapus $title?',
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
    final spillBillProvider = Provider.of<SpillBillProvider>(context);
    final spillBills = spillBillProvider.spillBills;

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.green[400],
            child: const Center(
              child: Text(
                'Spill Bill',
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
              itemCount: spillBills.length,
              itemBuilder: (context, index) {
                final spillBill = spillBills[index];
                return ExpansionTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(spillBill.name,
                          style: const TextStyle(fontFamily: 'ComicNeue')),
                      Text(
                          'Total: Rp ${spillBill.totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(fontFamily: 'ComicNeue')),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.green),
                        onPressed: () {
                          showAddItemDialog(context, spillBill.id);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDeleteConfirmationDialog(
                            context: context,
                            title: 'data ${spillBill.name}',
                            onConfirm: () {
                              spillBillProvider.deleteSpillBill(spillBill.id);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  children: spillBill.items.map((item) {
                    return ListTile(
                      title: Text(item.title,
                          style: const TextStyle(fontFamily: 'ComicNeue')),
                      subtitle: Text('Rp ${item.amount.toStringAsFixed(0)}',
                          style: const TextStyle(fontFamily: 'ComicNeue')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.blue, size: 20),
                            onPressed: () {
                              showEditItemDialog(context, spillBill.id, item);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red, size: 20),
                            onPressed: () {
                              showDeleteConfirmationDialog(
                                context: context,
                                title: 'keperluan "${item.title}"',
                                onConfirm: () {
                                  spillBillProvider.deleteItem(
                                      spillBill.id, item.id);
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showAddNameDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

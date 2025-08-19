import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';
import '../models/budget_plan.dart';

class AddBudgetItemScreen extends StatelessWidget {
  final String planId;

  const AddBudgetItemScreen({super.key, required this.planId});

  void _showAddItemDialog(BuildContext context, BudgetProvider provider) {
    final formKey = GlobalKey<FormState>();
    String description = '';
    int jumlah = 0;
    double harga = 0;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Item',
              style: TextStyle(fontFamily: 'ComicNeue')),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Keperluan',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Tidak boleh kosong'
                      : null,
                  onSaved: (value) => description = value!.trim(),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Jumlah',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                  validator: (value) => value == null ||
                          int.tryParse(value.trim()) == null ||
                          int.parse(value) <= 0
                      ? 'Jumlah tidak valid'
                      : null,
                  onSaved: (value) => jumlah = int.parse(value!.trim()),
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp)',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                  validator: (value) => value == null ||
                          double.tryParse(value.trim()) == null ||
                          double.parse(value) <= 0
                      ? 'Harga tidak valid'
                      : null,
                  onSaved: (value) => harga = double.parse(value!.trim()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  provider.addItem(planId, description, jumlah, harga);
                  Navigator.pop(dialogContext);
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

  void _showEditDialog(
      BuildContext context, BudgetProvider provider, BudgetItem item) {
    final formKey = GlobalKey<FormState>();
    String desc = item.description;
    int jumlah = item.jumlah;
    double harga = item.harga;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Item',
              style: TextStyle(fontFamily: 'ComicNeue')),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: desc,
                  decoration: const InputDecoration(
                      labelText: 'Keperluan',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue')),
                  onSaved: (val) => desc = val!.trim(),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Tidak boleh kosong' : null,
                ),
                TextFormField(
                  initialValue: jumlah.toString(),
                  decoration: const InputDecoration(
                      labelText: 'Jumlah',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue')),
                  keyboardType: TextInputType.number,
                  onSaved: (val) => jumlah = int.parse(val!),
                  validator: (val) => val == null ||
                          int.tryParse(val.trim()) == null ||
                          int.parse(val) <= 0
                      ? 'Jumlah tidak valid'
                      : null,
                ),
                TextFormField(
                  initialValue: harga.toString(),
                  decoration: const InputDecoration(
                      labelText: 'Harga (Rp)',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue')),
                  keyboardType: TextInputType.number,
                  onSaved: (val) => harga = double.parse(val!),
                  validator: (val) => val == null ||
                          double.tryParse(val.trim()) == null ||
                          double.parse(val) <= 0
                      ? 'Harga tidak valid'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal',
                  style: TextStyle(fontFamily: 'ComicNeue')),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();
                  provider.editItem(planId, item.id, desc, jumlah, harga);
                  Navigator.pop(ctx);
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

  void _showDeleteConfirmation(
      BuildContext context, BudgetProvider provider, BudgetItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus',
            style: TextStyle(fontFamily: 'ComicNeue')),
        content: Text('Yakin ingin menghapus "${item.description}"?',
            style: const TextStyle(fontFamily: 'ComicNeue')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child:
                const Text('Batal', style: TextStyle(fontFamily: 'ComicNeue')),
          ),
          TextButton(
            onPressed: () {
              provider.deleteItem(planId, item.id);
              Navigator.of(ctx).pop();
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
    final provider = Provider.of<BudgetProvider>(context);
    final plan = provider.plans.firstWhere((p) => p.id == planId,
        orElse: () => BudgetPlan(id: '', title: ''));

    if (plan.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(
            title:
                const Text('Error', style: TextStyle(fontFamily: 'ComicNeue'))),
        body: const Center(
            child: Text('Rencana tidak ditemukan',
                style: TextStyle(fontFamily: 'ComicNeue'))),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Budget ${plan.title}',
            style: const TextStyle(fontFamily: 'ComicNeue')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tersisa: Rp ${plan.totalRemaining.toStringAsFixed(0)} | Terpakai: Rp ${plan.totalSpent.toStringAsFixed(0)}',
              style: const TextStyle(fontFamily: 'ComicNeue', fontSize: 16),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 850),
                  child: DataTable(
                    columnSpacing: 16,
                    headingRowColor:
                        MaterialStateProperty.all(Colors.green[100]),
                    border: TableBorder.all(color: Colors.grey[300]!),
                    columns: const [
                      DataColumn(
                          label: Text('No',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Keperluan',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Jumlah',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Harga (Rp)',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Total Harga (Rp)',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Centang',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                      DataColumn(
                          label: Text('Aksi',
                              style: TextStyle(fontFamily: 'ComicNeue'))),
                    ],
                    rows: List.generate(plan.items.length, (i) {
                      final item = plan.items[i];
                      return DataRow(cells: [
                        DataCell(Text('${i + 1}',
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                        DataCell(Text(item.description,
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                        DataCell(Text('${item.jumlah}',
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                        DataCell(Text('${item.harga}',
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                        DataCell(Text(item.total.toStringAsFixed(0),
                            style: const TextStyle(fontFamily: 'ComicNeue'))),
                        DataCell(Checkbox(
                          value: item.isChecked,
                          onChanged: (val) =>
                              provider.toggleItemCheck(planId, item.id, val!),
                        )),
                        DataCell(Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue, size: 20),
                              onPressed: () =>
                                  _showEditDialog(context, provider, item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red, size: 20),
                              onPressed: () => _showDeleteConfirmation(
                                  context, provider, item),
                            ),
                          ],
                        )),
                      ]);
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context, provider),
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../providers/wallet_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? transaction;
  final bool isSpillBill;

  const AddTransactionScreen({
    super.key,
    this.transaction,
    this.isSpillBill = false,
  });

  @override
  _AddTransactionScreenState createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _description = '';
  double _amount = 0;
  String _category = 'Lainnya';
  DateTime _date = DateTime.now();
  bool _isIncome = false;
  String? _note;
  String? _selectedWallet;

  final List<String> _incomeCategories = [
    'Gaji',
    'Investasi',
    'Bonus',
    'Lainnya'
  ];
  final List<String> _expenseCategories = [
    'Transport',
    'Makanan',
    'Kebutuhan',
    'Lainnya'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _description = widget.transaction!.description;
      _amount = widget.transaction!.amount;
      _category = widget.transaction!.category;
      _date = widget.transaction!.date;
      _isIncome = widget.transaction!.isIncome;
      _note = widget.transaction!.note;
      _selectedWallet = widget.transaction!.walletName;
    } else {
      _category =
          _isIncome ? _incomeCategories.first : _expenseCategories.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletProvider = Provider.of<WalletProvider>(context);
    final walletNames = walletProvider.wallets.map((w) => w.name).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSpillBill ? 'Tambah Spill Bill' : 'Tambah Transaksi',
          style: const TextStyle(fontFamily: 'ComicNeue'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (!widget.isSpillBill) ...[
                  DropdownButtonFormField<bool>(
                    value: _isIncome,
                    decoration: const InputDecoration(
                      labelText: 'Tipe',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: true,
                        child: Text('Pemasukan',
                            style: TextStyle(fontFamily: 'ComicNeue')),
                      ),
                      DropdownMenuItem(
                        value: false,
                        child: Text('Pengeluaran',
                            style: TextStyle(fontFamily: 'ComicNeue')),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _isIncome = value!;
                        _category =
                            (_isIncome ? _incomeCategories : _expenseCategories)
                                .first;
                      });
                    },
                  ),
                ],
                DropdownButtonFormField<String>(
                  value: _selectedWallet,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Dompet',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  items: walletNames.map((name) {
                    return DropdownMenuItem(
                      value: name,
                      child: Text(name,
                          style: const TextStyle(fontFamily: 'ComicNeue')),
                    );
                  }).toList(),
                  validator: (value) =>
                      value == null ? 'Pilih dompet terlebih dahulu' : null,
                  onChanged: (value) => setState(() => _selectedWallet = value),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: _description,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                  validator: (value) =>
                      value!.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
                  onSaved: (value) => _description = value!,
                ),
                TextFormField(
                  initialValue: _amount > 0 ? _amount.toString() : '',
                  decoration: const InputDecoration(
                    labelText: 'Jumlah (Rp)',
                    labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                  ),
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                  keyboardType: TextInputType.number,
                  validator: (value) => double.tryParse(value!) == null
                      ? 'Masukkan jumlah yang valid'
                      : null,
                  onSaved: (value) => _amount = double.parse(value!),
                ),
                if (!widget.isSpillBill) ...[
                  DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                    ),
                    items: (_isIncome ? _incomeCategories : _expenseCategories)
                        .map((category) => DropdownMenuItem(
                              value: category,
                              child: Text(category,
                                  style:
                                      const TextStyle(fontFamily: 'ComicNeue')),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _category = value!),
                  ),
                  ListTile(
                    title: Text(
                      'Tanggal: ${DateFormat('EEEE, d MMMM yyyy').format(_date)}',
                      style: const TextStyle(fontFamily: 'ComicNeue'),
                    ),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                  TextFormField(
                    initialValue: _note,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                    ),
                    style: const TextStyle(fontFamily: 'ComicNeue'),
                    onSaved: (value) => _note = value,
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();
                      final provider = Provider.of<TransactionProvider>(context,
                          listen: false);

                      if (widget.transaction == null) {
                        provider.addTransaction(
                          description: _description,
                          amount: _amount,
                          category:
                              widget.isSpillBill ? 'Spill Bill' : _category,
                          date: _date,
                          isIncome: widget.isSpillBill ? false : _isIncome,
                          walletName: _selectedWallet!,
                          note: _note,
                          isSpillBill: widget.isSpillBill,
                        );
                      } else {
                        provider.updateTransaction(
                          id: widget.transaction!.id,
                          description: _description,
                          amount: _amount,
                          category:
                              widget.isSpillBill ? 'Spill Bill' : _category,
                          date: _date,
                          isIncome: widget.isSpillBill ? false : _isIncome,
                          walletName: _selectedWallet!,
                          note: _note,
                          isSpillBill: widget.isSpillBill,
                        );
                      }

                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Simpan',
                      style: TextStyle(fontFamily: 'ComicNeue')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

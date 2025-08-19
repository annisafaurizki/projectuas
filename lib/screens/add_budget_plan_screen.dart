import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/budget_plan.dart';
import '../providers/budget_provider.dart';

class AddBudgetPlanScreen extends StatefulWidget {
  final BudgetPlan? plan;

  const AddBudgetPlanScreen({super.key, this.plan});

  @override
  State<AddBudgetPlanScreen> createState() => _AddBudgetPlanScreenState();
}

class _AddBudgetPlanScreenState extends State<AddBudgetPlanScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;

  @override
  void initState() {
    super.initState();
    _title = widget.plan?.title ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.plan != null;
    final provider = Provider.of<BudgetProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Rencana Anggaran' : 'Tambah Rencana Anggaran',
          style: const TextStyle(fontFamily: 'ComicNeue'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(
                  labelText: 'Judul (contoh: Liburan Bali)',
                  labelStyle: TextStyle(fontFamily: 'ComicNeue'),
                ),
                style: const TextStyle(fontFamily: 'ComicNeue'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
                onSaved: (value) => _title = value!.trim(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _formKey.currentState!.save();

                    if (isEditing) {
                      provider.editPlan(widget.plan!.id, _title);
                    } else {
                      provider.addPlan(_title);
                    }

                    Navigator.pop(context);
                  }
                },
                child: Text(
                  isEditing ? 'Simpan Perubahan' : 'Simpan',
                  style: const TextStyle(fontFamily: 'ComicNeue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

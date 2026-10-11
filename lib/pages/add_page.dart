import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';
import '../db/hive_boxes.dart';

class AddPage extends StatefulWidget {
  @override
  _AddPageState createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'expense';
  double _amount = 0.0;
  DateTime _date = DateTime.now();
  String _category = '';
  String _note = '';

  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _categoryCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _categoryCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final tx = TransactionModel(
      type: _type,
      amount: _amount,
      date: _date,
      category: _category,
      note: _note,
    );

    final box = Boxes.getTransactions();
    await box.add(tx);

    _amountCtrl.clear();
    _categoryCtrl.clear();
    _noteCtrl.clear();

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Transaction Saved')));
  }

  @override
  Widget build(BuildContext context) {
    // Pastel Colors
    const pastelBlue = Color(0xFFA7C7E7);
    const pastelYellow = Color(0xFFFFF8D6);
    const pastelOrange = Color(0xFFF6C69E);

    return Scaffold(
      backgroundColor: pastelYellow,
      appBar: AppBar(
        backgroundColor: pastelBlue,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Add Transaction",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                blurRadius: 8,
                offset: Offset(0, 3),
                color: Colors.black12,
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// TYPE CHIPS (smaller)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ChoiceChip(
                      label: const Text('Expense'),
                      selected: _type == 'expense',
                      selectedColor: Colors.red.shade100,
                      backgroundColor: Colors.grey.shade200,
                      onSelected: (_) => setState(() => _type = 'expense'),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        color: _type == 'expense' ? Colors.red : Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Income'),
                      selected: _type == 'income',
                      selectedColor: Colors.green.shade100,
                      backgroundColor: Colors.grey.shade200,
                      onSelected: (_) => setState(() => _type = 'income'),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        color:
                            _type == 'income' ? Colors.green : Colors.black87,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                /// AMOUNT FIELD
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: pastelInput("Amount"),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter amount';
                    if (double.tryParse(v) == null) return 'Invalid number';
                    return null;
                  },
                  onSaved: (v) => _amount = double.parse(v!),
                ),

                const SizedBox(height: 14),

                /// DATE FIELD
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(
                    color: pastelBlue.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Date: ${DateFormat.yMMMd().format(_date)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _pickDate,
                        child: const Text(
                          "Change",
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                /// CATEGORY FIELD
                TextFormField(
                  controller: _categoryCtrl,
                  decoration: pastelInput("Category"),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Enter category';
                    return null;
                  },
                  onSaved: (v) => _category = v!,
                ),

                const SizedBox(height: 14),

                /// NOTE FIELD
                TextFormField(
                  controller: _noteCtrl,
                  decoration: pastelInput("Note (Optional)"),
                  onSaved: (v) => _note = v ?? '',
                ),

                const SizedBox(height: 24),

                /// SAVE BUTTON (smaller)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pastelOrange,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 1,
                    ),
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Compact pastel input field
  InputDecoration pastelInput(String text) {
    return InputDecoration(
      labelText: text,
      labelStyle: const TextStyle(fontSize: 14),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
    );
  }
}

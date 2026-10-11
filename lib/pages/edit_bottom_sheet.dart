import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction_model.dart';

void showEditSheet(
  BuildContext context,
  TransactionModel tx,
  VoidCallback onSave,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => EditSheet(tx: tx, onSave: onSave),
  );
}

class EditSheet extends StatefulWidget {
  final TransactionModel tx;
  final VoidCallback onSave;

  const EditSheet({required this.tx, required this.onSave});

  @override
  State<EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<EditSheet> {
  late String type;
  late double amount;
  late String category;
  late String note;
  late DateTime date;

  final amt = TextEditingController();
  final cat = TextEditingController();
  final nt = TextEditingController();

  @override
  void initState() {
    type = widget.tx.type;
    amount = widget.tx.amount;
    category = widget.tx.category;
    note = widget.tx.note;
    date = widget.tx.date;

    amt.text = amount.toString();
    cat.text = category;
    nt.text = note;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      maxChildSize: 0.85,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: controller,
            children: [
              Center(child: Container(width: 50, height: 5, color: Colors.grey)),

              const SizedBox(height: 18),

              /// TYPE TOGGLE (Missing earlier!)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text("Expense"),
                    selected: type == "expense",
                    onSelected: (v) => setState(() => type = "expense"),
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Income"),
                    selected: type == "income",
                    onSelected: (v) => setState(() => type = "income"),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              TextField(
                controller: amt,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Amount"),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: cat,
                decoration: const InputDecoration(labelText: "Category"),
              ),

              const SizedBox(height: 12),

              TextField(
                controller: nt,
                decoration: const InputDecoration(labelText: "Note"),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Text("Date: ${DateFormat.yMMMd().format(date)}"),
                  const Spacer(),
                  TextButton(
                      onPressed: pickDate, child: const Text("Change Date")),
                ],
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: save,
                child: const Text("Save"),
              ),
            ],
          ),
        );
      },
    );
  }

  void pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) {
      setState(() => date = d);
    }
  }

  void save() {
    widget.tx.type = type;
    widget.tx.amount = double.tryParse(amt.text) ?? widget.tx.amount;
    widget.tx.category = cat.text;
    widget.tx.note = nt.text;
    widget.tx.date = date;

    widget.tx.save();

    widget.onSave(); // refresh UI
    Navigator.pop(context);
  }
}

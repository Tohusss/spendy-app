import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../db/hive_boxes.dart';
import '../models/transaction_model.dart';

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String query = "";
  String filter = "all";

  @override
  Widget build(BuildContext context) {
    final box = Boxes.getTransactions();

    return Scaffold(
      appBar: AppBar(title: const Text("Search")),
      body: Column(
        children: [
          // ⭐ Search Field
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: "Search by category or note",
                filled: true,
              ),
              onChanged: (v) => setState(() => query = v),
            ),
          ),

          // ⭐ Filter Chips
          Wrap(
            spacing: 10,
            children: [
              filterChip("all"),
              filterChip("income"),
              filterChip("expense"),
            ],
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: box.listenable(),
              builder: (context, _, __) {
                final results = box.values.where((t) {
                  final match =
                      t.category.toLowerCase().contains(query.toLowerCase()) ||
                          t.note.toLowerCase().contains(query.toLowerCase());

                  if (filter == "all") return match;
                  return match && t.type == filter;
                }).toList();

                if (results.isEmpty) {
                  return const Center(child: Text("No results found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: results.length,
                  itemBuilder: (context, i) {
                    final t = results[i];
                    return ListTile(
                      leading: Icon(
                        t.type == "income"
                            ? Icons.arrow_downward
                            : Icons.arrow_upward,
                        color: t.type == "income" ? Colors.green : Colors.red,
                      ),
                      title: Text(t.category),
                      subtitle: Text(t.note),
                      trailing: Text(
                        "${t.type == "income" ? "+" : "-"}${t.amount}",
                        style: TextStyle(
                          color: t.type == "income" ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget filterChip(String label) {
    final selected = filter == label;
    return ChoiceChip(
      label: Text(label.toUpperCase()),
      selected: selected,
      onSelected: (v) => setState(() => filter = label),
      selectedColor: Colors.blue.shade300,
    );
  }
}

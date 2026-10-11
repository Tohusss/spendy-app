import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/hive_boxes.dart';
import '../models/transaction_model.dart';

class ReportPage extends StatelessWidget {
  final box = Boxes.getTransactions();

  Map<String, Map<String, double>> _monthlySummary() {
    final Map<String, Map<String, double>> data = {};

    for (var t in box.values) {
      final key = DateFormat.yMMMM().format(t.date); // February 2025

      data.putIfAbsent(key, () => {'income': 0.0, 'expense': 0.0});
      data[key]![t.type] = (data[key]![t.type] ?? 0) + t.amount;
    }

    return data;
  }

  /// Removes .00 when not needed
  String clean(double n) {
    if (n % 1 == 0) return n.toInt().toString();
    return n.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final summary = _monthlySummary();

    // ⭐ Convert month names back to dates for proper sorting
    final months = summary.keys.toList()
      ..sort((a, b) {
        final da = DateFormat.yMMMM().parse(a);
        final db = DateFormat.yMMMM().parse(b);
        return db.compareTo(da); // newest first
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Report"),
        centerTitle: true,
      ),
      body: summary.isEmpty
          ? const Center(child: Text("No data available"))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: months.length,
              itemBuilder: (context, index) {
                final month = months[index];
                final income = summary[month]!['income'] ?? 0;
                final expense = summary[month]!['expense'] ?? 0;
                final balance = income - expense;

                return Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF), // soft pastel lavender
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Month Title
                      Text(
                        month,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4B3B79),
                        ),
                      ),

                      const SizedBox(height: 10),

                      /// Income Row
                      Row(
                        children: [
                          _label("Income"),
                          const SizedBox(width: 8),
                          Text(
                            clean(income),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                                fontSize: 15),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      /// Expense Row
                      Row(
                        children: [
                          _label("Expense"),
                          const SizedBox(width: 8),
                          Text(
                            clean(expense),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                                fontSize: 15),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// Balance Box
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: balance >= 0
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Balance",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 15),
                            ),
                            Text(
                              clean(balance),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: balance >= 0 ? Colors.green : Colors.red,
                              ),
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }

  /// Soft label box
  Widget _label(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}

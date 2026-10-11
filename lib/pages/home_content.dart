import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../db/hive_boxes.dart';
import '../models/transaction_model.dart';
import 'edit_bottom_sheet.dart';

class HomeContent extends StatefulWidget {
  @override
  _HomeContentState createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  Box<TransactionModel> box = Boxes.getTransactions();
  DateTime selected = DateTime.now();

  List<TransactionModel> getTx(DateTime m) {
    final list = box.values
        .where((t) => t.date.year == m.year && t.date.month == m.month)
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double income(DateTime m) =>
      getTx(m).where((t) => t.type == "income").fold(0, (s, t) => s + t.amount);

  double expense(DateTime m) => getTx(m)
      .where((t) => t.type == "expense")
      .fold(0, (s, t) => s + t.amount);

  // DELETE
  void deleteTx(TransactionModel t) async {
    await t.delete();
    setState(() {});
  }

  // REFRESH AFTER EDIT
  void refreshAfterEdit() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (_, __, ___) {
        final txList = getTx(selected);
        final inc = income(selected);
        final exp = expense(selected);
        final bal = inc - exp;

        return Column(
          children: [
            const SizedBox(height: 12),

            /// ⭐ SUMMARY CARDS (Responsive + Clean)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double cardWidth = (constraints.maxWidth - 24) / 3;

                  return Row(
                    children: [
                      summaryCard("Income", inc, Colors.green, cardWidth),
                      const SizedBox(width: 8),
                      summaryCard("Expense", exp, Colors.red, cardWidth),
                      const SizedBox(width: 8),
                      summaryCard("Balance", bal, Colors.blue, cardWidth),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            /// MONTH SELECTOR
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                    onPressed: () => setState(() =>
                        selected = DateTime(selected.year, selected.month - 1)),
                    icon: const Icon(Icons.chevron_left)),
                Text(
                  DateFormat.yMMMM().format(selected),
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                IconButton(
                    onPressed: () => setState(() =>
                        selected = DateTime(selected.year, selected.month + 1)),
                    icon: const Icon(Icons.chevron_right)),
              ],
            ),

            const SizedBox(height: 8),

            /// LIST OF TRANSACTIONS
            Expanded(
              child: txList.isEmpty
                  ? const Center(child: Text("No transactions this month"))
                  : ListView.builder(
                      itemCount: txList.length,
                      itemBuilder: (_, i) {
                        final t = txList[i];

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: Slidable(
                            key: ValueKey(t.key),

                            /// ⭐ CUSTOM FULL-WIDTH ACTION BUTTONS
                            endActionPane: ActionPane(
                              motion: const StretchMotion(),
                              children: [
                                // EDIT BUTTON
                                Expanded(
                                  child: Container(
                                    color: const Color(0xFFF6C69E),
                                    child: InkWell(
                                      onTap: () => showEditSheet(
                                          context, t, refreshAfterEdit),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Icon(Icons.edit_rounded,
                                              color: Colors.black, size: 20),
                                          SizedBox(height: 4),
                                          Text(
                                            "Edit",
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.black),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                // DELETE BUTTON
                                Expanded(
                                  child: Container(
                                    color: Colors.redAccent,
                                    child: InkWell(
                                      onTap: () => deleteTx(t),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: const [
                                          Icon(Icons.delete_forever_rounded,
                                              color: Colors.white, size: 20),
                                          SizedBox(height: 4),
                                          Text(
                                            "Delete",
                                            style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            /// ⭐ BEAUTIFUL TRANSACTION CARD
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFBEFEF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  /// ICON
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: t.type == "income"
                                        ? Colors.green.shade100
                                        : Colors.red.shade100,
                                    child: Text(
                                      t.emoji ??
                                          (t.type == "income" ? "🟢" : "🔴"),
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  /// CATEGORY + NOTE
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.category,
                                          style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${DateFormat.yMMMd().format(t.date)} • ${t.note}",
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// AMOUNT
                                  Text(
                                    "${t.type == 'income' ? '+' : '-'} ${_cleanNumber(t.amount)}",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: t.type == "income"
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            )
          ],
        );
      },
    );
  }

  /// ⭐ CLEAN, RESPONSIVE SUMMARY CARD
  Widget summaryCard(
      String title, double value, MaterialColor color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color.shade700),
          ),
          const SizedBox(height: 6),
          Text(
            _cleanNumber(value),
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color.shade900),
          ),
        ],
      ),
    );
  }

  /// Remove `.00` from whole numbers
  String _cleanNumber(double n) {
    if (n % 1 == 0) return n.toInt().toString();
    return n.toStringAsFixed(2);
  }
}

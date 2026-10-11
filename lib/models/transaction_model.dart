import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String type; // "income" or "expense"

  @HiveField(1)
  double amount;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  String category;

  @HiveField(4)
  String note;

  @HiveField(5)
  String? emoji;  // NEW FIELD (optional)

  TransactionModel({
    required this.type,
    required this.amount,
    required this.date,
    required this.category,
    this.note = "",
    this.emoji, // NEW
  });
}

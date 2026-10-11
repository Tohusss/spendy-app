import 'package:hive/hive.dart';
import '../models/transaction_model.dart';

class Boxes {
  static Box<TransactionModel> getTransactions() =>
      Hive.box<TransactionModel>('transactionsBox');

  static Box getProfile() =>
      Hive.box('profileBox');
}

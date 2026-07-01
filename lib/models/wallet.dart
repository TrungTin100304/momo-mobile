import 'transaction.dart';

class Wallet {
  double balance;
  List<Transaction> transactions;

  Wallet({
    this.balance = 100000.0,
    List<Transaction>? transactions,
  }) : transactions = transactions ?? [];

  void addTransaction(Transaction transaction) {
    transactions.insert(0, transaction);
  }

  bool deductBalance(double amount) {
    if (balance >= amount) {
      balance -= amount;
      return true;
    }
    return false;
  }

  void addBalance(double amount) {
    balance += amount;
  }
}

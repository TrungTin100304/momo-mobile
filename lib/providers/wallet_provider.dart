import 'package:flutter/foundation.dart';
import '../models/wallet.dart';
import '../models/transaction.dart';
import '../services/recharge_service.dart';
import '../services/notification_service.dart';

class WalletProvider extends ChangeNotifier {
  final Wallet _wallet = Wallet();
  final RechargeService _rechargeService = RechargeService();
  final PushNotificationService _notificationService = PushNotificationService();

  double get balance => _wallet.balance;
  List<Transaction> get transactions => _wallet.transactions;
  PushNotificationService get notificationService => _notificationService;

  Future<bool> verifyPin(String pin) async {
    final result = await _rechargeService.verifyPin(pin);
    return result['success'] == true;
  }

  Future<Map<String, dynamic>> rechargePhone(String phone, double amount) async {
    if (_wallet.balance < amount) {
      _notificationService.showLowBalanceWarning(currentBalance: _wallet.balance);
      return {
        'success': false,
        'message': 'Số dư không đủ'
      };
    }

    final result = await _rechargeService.rechargePhone(
      phoneNumber: phone,
      amount: amount,
    );

    if (result['success']) {
      _wallet.deductBalance(amount);
      _wallet.addTransaction(result['transaction'] as Transaction);
      _notificationService.showRechargeSuccessNotification(
        phoneNumber: phone,
        amount: amount,
      );
      notifyListeners();
    }

    return result;
  }

  Future<Map<String, dynamic>> depositMoney(double amount) async {
    final result = await _rechargeService.depositMoney(amount: amount);

    if (result['success']) {
      _wallet.addBalance(amount);
      _wallet.addTransaction(result['transaction'] as Transaction);
      _notificationService.showDepositSuccessNotification(amount: amount);
      notifyListeners();
    }

    return result;
  }

  Future<Map<String, dynamic>> withdrawMoney(double amount) async {
    if (_wallet.balance < amount) {
      _notificationService.showLowBalanceWarning(currentBalance: _wallet.balance);
      return {
        'success': false,
        'message': 'Số dư không đủ'
      };
    }

    await Future.delayed(const Duration(milliseconds: 1000));
    _wallet.deductBalance(amount);
    
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'withdraw',
      amount: amount,
      phoneNumber: '',
      timestamp: DateTime.now(),
      status: 'success',
    );
    
    _wallet.addTransaction(transaction);
    _notificationService.showNotification(
      title: '💸 Rút tiền thành công',
      body: 'Đã rút ${_formatCurrency(amount)} từ ví MoMo',
      data: {
        'type': 'withdraw',
        'amount': amount.toString(),
      },
    );
    notifyListeners();

    return {
      'success': true,
      'message': 'Rút tiền thành công',
      'transaction': transaction,
    };
  }

  Future<Map<String, dynamic>> transferMoney({
    required String phoneNumber,
    required double amount,
    required String message,
  }) async {
    if (_wallet.balance < amount) {
      _notificationService.showLowBalanceWarning(currentBalance: _wallet.balance);
      return {
        'success': false,
        'message': 'Số dư không đủ'
      };
    }

    await Future.delayed(const Duration(milliseconds: 1200));
    _wallet.deductBalance(amount);
    
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'transfer',
      amount: amount,
      phoneNumber: phoneNumber,
      timestamp: DateTime.now(),
      status: 'success',
    );
    
    _wallet.addTransaction(transaction);
    _notificationService.showNotification(
      title: '💸 Chuyển tiền thành công',
      body: 'Đã chuyển ${_formatCurrency(amount)} đến số $phoneNumber. Lời nhắn: $message',
      data: {
        'type': 'transfer',
        'phoneNumber': phoneNumber,
        'amount': amount.toString(),
      },
    );
    notifyListeners();

    return {
      'success': true,
      'message': 'Chuyển tiền thành công',
      'transaction': transaction,
    };
  }

  String _formatCurrency(double amount) {
    final formatted = amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted VNĐ';
  }

  void refresh() {
    notifyListeners();
  }
}

import 'dart:math';
import '../models/transaction.dart';

class RechargeService {
  static const String defaultPin = '123456';

  Future<Map<String, dynamic>> rechargePhone({
    required String phoneNumber,
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    if (phoneNumber.length < 10) {
      return {
        'success': false,
        'message': 'Số điện thoại không hợp lệ'
      };
    }

    if (amount < 10000 || amount > 500000) {
      return {
        'success': false,
        'message': 'Số tiền phải từ 10,000 - 500,000 VNĐ'
      };
    }

    final transaction = Transaction(
      id: _generateId(),
      type: 'recharge',
      amount: amount,
      phoneNumber: phoneNumber,
      timestamp: DateTime.now(),
      status: 'success',
    );

    return {
      'success': true,
      'message': 'Nạp tiền thành công',
      'transaction': transaction,
      'fee': 0.0,
    };
  }

  Future<Map<String, dynamic>> verifyPin(String pin) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (pin == defaultPin) {
      return {
        'success': true,
        'message': 'PIN hợp lệ'
      };
    }
    return {
      'success': false,
      'message': 'PIN không đúng'
    };
  }

  Future<Map<String, dynamic>> depositMoney({
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));

    final transaction = Transaction(
      id: _generateId(),
      type: 'deposit',
      amount: amount,
      phoneNumber: '',
      timestamp: DateTime.now(),
      status: 'success',
    );

    return {
      'success': true,
      'message': 'Nạp tiền thành công',
      'transaction': transaction,
    };
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(1000).toString();
  }
}

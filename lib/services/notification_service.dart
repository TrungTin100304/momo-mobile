import 'dart:async';
import 'package:flutter/foundation.dart';

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  final List<Map<String, String>> _notificationHistory = [];
  final StreamController<Map<String, String>> _notificationController =
      StreamController<Map<String, String>>.broadcast();

  Stream<Map<String, String>> get onNotification => _notificationController.stream;
  List<Map<String, String>> get notificationHistory => List.unmodifiable(_notificationHistory);

  void showNotification({
    required String title,
    required String body,
    Map<String, String>? data,
  }) {
    final notification = {
      'title': title,
      'body': body,
      'timestamp': DateTime.now().toIso8601String(),
      if (data != null) ...data,
    };

    _notificationHistory.insert(0, notification);
    _notificationController.add(notification);

    debugPrint('📱 [PUSH NOTIFICATION]');
    debugPrint('   Title: $title');
    debugPrint('   Body: $body');
    debugPrint('   Time: ${notification['timestamp']}');
  }

  void showRechargeSuccessNotification({
    required String phoneNumber,
    required double amount,
  }) {
    showNotification(
      title: '🎉 Nạp tiền thành công',
      body: 'Đã nạp ${_formatCurrency(amount)} vào số $phoneNumber',
      data: {
        'type': 'recharge',
        'phoneNumber': phoneNumber,
        'amount': amount.toString(),
      },
    );
  }

  void showDepositSuccessNotification({
    required double amount,
  }) {
    showNotification(
      title: '💰 Nạp tiền vào ví',
      body: 'Đã nạp ${_formatCurrency(amount)} vào ví MoMo',
      data: {
        'type': 'deposit',
        'amount': amount.toString(),
      },
    );
  }

  void showLowBalanceWarning({
    required double currentBalance,
  }) {
    showNotification(
      title: '⚠️ Cảnh báo số dư',
      body: 'Số dư ví của bạn chỉ còn ${_formatCurrency(currentBalance)}',
      data: {
        'type': 'warning',
        'currentBalance': currentBalance.toString(),
      },
    );
  }

  void showTransactionNotification({
    required String type,
    required double amount,
    required String status,
  }) {
    final titles = {
      'recharge': '📱 Nạp tiền điện thoại',
      'deposit': '💰 Nạp tiền vào ví',
      'payment': '🛒 Thanh toán',
    };

    final bodies = {
      'success': 'Giao dịch thành công: ${_formatCurrency(amount)}',
      'pending': 'Giao dịch đang xử lý: ${_formatCurrency(amount)}',
      'failed': 'Giao dịch thất bại: ${_formatCurrency(amount)}',
    };

    showNotification(
      title: titles[type] ?? '📋 Thông báo',
      body: bodies[status] ?? 'Cập nhật trạng thái giao dịch',
      data: {
        'type': type,
        'amount': amount.toString(),
        'status': status,
      },
    );
  }

  void clearHistory() {
    _notificationHistory.clear();
  }

  String _formatCurrency(double amount) {
    final formatted = amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$formatted VNĐ';
  }

  void dispose() {
    _notificationController.close();
  }
}

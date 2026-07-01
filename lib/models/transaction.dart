class Transaction {
  final String id;
  final String type;
  final double amount;
  final String phoneNumber;
  final DateTime timestamp;
  final String status;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.phoneNumber,
    required this.timestamp,
    required this.status,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      phoneNumber: json['phoneNumber'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      status: json['status'] as String,
    );
  }
}

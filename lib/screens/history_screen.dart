import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/wallet_provider.dart';
import '../models/transaction.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _filterType = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _filterType = 'all';
            break;
          case 1:
            _filterType = 'recharge';
            break;
          case 2:
            _filterType = 'deposit';
            break;
        }
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTabBar(),
        Expanded(
          child: _buildTransactionList(),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFFA21B1B),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFFA21B1B),
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Tất cả'),
          Tab(text: 'Nạp tiền'),
          Tab(text: 'Nhận tiền'),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    return Consumer<WalletProvider>(
      builder: (context, wallet, _) {
        List<Transaction> filteredTx = wallet.transactions;
        
        if (_filterType != 'all') {
          filteredTx = wallet.transactions
              .where((tx) => tx.type == _filterType)
              .toList();
        }

        if (filteredTx.isEmpty) {
          return _buildEmptyState();
        }

        final groupedTx = _groupTransactionsByDate(filteredTx);

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: groupedTx.length,
          itemBuilder: (context, index) {
            final dateKey = groupedTx.keys.elementAt(index);
            final transactions = groupedTx[dateKey]!;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateHeader(dateKey),
                ...transactions.map((tx) => _buildTransactionCard(tx)),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDateHeader(String dateKey) {
    String displayDate;
    final today = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final yesterday = DateFormat('dd/MM/yyyy').format(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    if (dateKey == today) {
      displayDate = 'Hôm nay';
    } else if (dateKey == yesterday) {
      displayDate = 'Hôm qua';
    } else {
      displayDate = dateKey;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        displayDate,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(Transaction tx) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
    final isRecharge = tx.type == 'recharge';

    IconData icon;
    Color iconColor;
    String title;
    Color amountColor;
    String amountPrefix;

    switch (tx.type) {
      case 'recharge':
        icon = Icons.phone_android;
        iconColor = const Color(0xFFFF6B6B);
        title = 'Nạp tiền điện thoại';
        amountColor = const Color(0xFFFF6B6B);
        amountPrefix = '-';
        break;
      case 'deposit':
        icon = Icons.add_circle;
        iconColor = const Color(0xFF4CAF50);
        title = 'Nạp tiền vào ví';
        amountColor = const Color(0xFF4CAF50);
        amountPrefix = '+';
        break;
      default:
        icon = Icons.swap_horiz;
        iconColor = const Color(0xFF2196F3);
        title = 'Giao dịch khác';
        amountColor = const Color(0xFF333333);
        amountPrefix = '';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showTransactionDetail(tx),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (isRecharge && tx.phoneNumber.isNotEmpty)
                        Text(
                          'Số: 0${tx.phoneNumber}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      Text(
                        DateFormat('HH:mm').format(tx.timestamp),
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$amountPrefix${formatter.format(tx.amount)}',
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: tx.status == 'success'
                            ? const Color(0xFF4CAF50).withOpacity(0.15)
                            : tx.status == 'pending'
                                ? const Color(0xFFFF9800).withOpacity(0.15)
                                : const Color(0xFFFF5252).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        tx.status == 'success'
                            ? 'Thành công'
                            : tx.status == 'pending'
                                ? 'Đang xử lý'
                                : 'Thất bại',
                        style: TextStyle(
                          color: tx.status == 'success'
                              ? const Color(0xFF4CAF50)
                              : tx.status == 'pending'
                                  ? const Color(0xFFFF9800)
                                  : const Color(0xFFFF5252),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có giao dịch nào',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Các giao dịch của bạn sẽ hiển thị tại đây',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(
    List<Transaction> transactions,
  ) {
    final Map<String, List<Transaction>> grouped = {};
    final dateFormat = DateFormat('dd/MM/yyyy');

    for (final tx in transactions) {
      final dateKey = dateFormat.format(tx.timestamp);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(tx);
    }

    return grouped;
  }

  void _showTransactionDetail(Transaction tx) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: Text(
                      'Chi tiết giao dịch',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildDetailRow('Mã giao dịch', tx.id),
                  _buildDetailRow('Loại giao dịch', 
                    tx.type == 'recharge' ? 'Nạp tiền điện thoại' : 'Nạp tiền vào ví'),
                  if (tx.phoneNumber.isNotEmpty)
                    _buildDetailRow('Số điện thoại', '0${tx.phoneNumber}'),
                  _buildDetailRow('Số tiền', formatter.format(tx.amount)),
                  _buildDetailRow('Phí', '0 VNĐ'),
                  _buildDetailRow('Thời gian', 
                    DateFormat('dd/MM/yyyy HH:mm:ss').format(tx.timestamp)),
                  _buildDetailRow('Trạng thái', 
                    tx.status == 'success' ? 'Thành công' : 'Thất bại',
                    valueColor: tx.status == 'success' 
                        ? const Color(0xFF4CAF50) 
                        : const Color(0xFFFF5252)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA21B1B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Đóng'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? Colors.black87,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

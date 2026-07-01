import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/wallet_provider.dart';
import '../models/transaction.dart';
import '../widgets/pin_dialog.dart';
import 'recharge_screen.dart';
import 'wallet_screen.dart';
import 'history_screen.dart';

class MoMoColors {
  static const Color primary = Color(0xFFB3006E);
  static const Color primaryLight = Color(0xFFFFF5F9);
  static const Color secondary = Color(0xFFB3166E);
  static const Color background = Color(0xFFF9F9F9);
  static const Color surfaceWhite = Colors.white;
  static const Color textPrimary = Color(0xFF1A1C1C);
  static const Color textSecondary = Color(0xFF584049);
  static const Color lightGray = Color(0xFFF3F3F3);
  static const Color success = Color(0xFF2EB872);
  static const Color error = Color(0xFFBA1A1A);
  static const Color warning = Color(0xFFFF9500);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedTab = 'home';
  bool _isBalanceVisible = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToTab(String tab) {
    setState(() {
      _selectedTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoMoColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // --- Top App Bar ---
  Widget _buildAppBar() {
    if (_selectedTab == 'wallet') {
      return _buildWalletAppBar();
    }
    return Consumer<WalletProvider>(
      builder: (context, wallet, _) {
        final notificationCount = wallet.notificationService.notificationHistory.length;
        return Container(
          color: MoMoColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: User Info
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 2,
                      ),
                      image: const DecorationImage(
                        image: NetworkImage(
                          'https://lh3.googleusercontent.com/aida-public/AB6AXuBI48-U6_tbqWqK6_ahuQ1Sw8HbBqw_lYLpyGMocehxpIf9hNoVmVJCCPHlmiZNME_rz3I2_ztO8scVzFCzUge4Xd5jF0m-86ELikA2B6dK0XDtFZbVbl-RGA2SeobWtNqsCcyUvrcFS-frNlWXJF18bUVdezB-ImlTP0NQ2-UViPZqCTY-D6HtjmDcjiKCL2syr5CJ-KyF2URPeQERDZvJX7Fgvr9dsS5MafgQCNw3WsWdyGPraupdVVqyVJkp56sm71UeBdvm6Z0',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Chào buổi sáng,',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        'Khang Huy',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Right: Notifications & Chat Icons
              Row(
                children: [
                  // Notification Button
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () => _showNotificationHistory(context),
                        icon: const Icon(
                          Icons.notifications_none_outlined,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      if (notificationCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: MoMoColors.error,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '$notificationCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  // Chat Button
                  IconButton(
                    onPressed: () => _showMockChatDialog(),
                    icon: const Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWalletAppBar() {
    return Consumer<WalletProvider>(
      builder: (context, wallet, _) {
        final notificationCount = wallet.notificationService.notificationHistory.length;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Chức năng tìm kiếm đang giả lập')),
                  );
                },
                icon: const Icon(
                  Icons.search,
                  color: MoMoColors.primary,
                  size: 24,
                ),
              ),
              Text(
                'Ví của tôi',
                style: GoogleFonts.plusJakartaSans(
                  color: MoMoColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: () => _showNotificationHistory(context),
                    icon: const Icon(
                      Icons.notifications_none_outlined,
                      color: MoMoColors.textSecondary,
                      size: 24,
                    ),
                  ),
                  if (notificationCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: MoMoColors.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '$notificationCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Main Body Switching ---
  Widget _buildBody() {
    switch (_selectedTab) {
      case 'home':
        return _buildHomeTab();
      case 'wallet':
        return const WalletScreen();
      case 'history':
        return const HistoryScreen();
      case 'profile':
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  // --- Home Tab ---
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bento Wallet & Quick Actions Card
          _buildWalletBentoCard(),
          // Search Bar
          _buildSearchBar(),
          // Banner Carousel
          _buildBannerCarousel(),
          // Main Services Grid
          _buildMainServicesGrid(),
          // Highlands Coffee Promotion Card
          _buildPromotionCard(),
          // Recent Transactions List
          _buildRecentTransactions(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // --- Wallet & Quick Actions Bento Card ---
  Widget _buildWalletBentoCard() {
    return Consumer<WalletProvider>(
      builder: (context, wallet, _) {
        final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
        final balanceText = _isBalanceVisible
            ? '${formatter.format(wallet.balance).trim()}đ'
            : '••••••••';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: MoMoColors.primary.withOpacity(0.08)),
            gradient: LinearGradient(
              colors: [
                MoMoColors.primary.withOpacity(0.06),
                MoMoColors.primary.withOpacity(0.01),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              // Top Balance Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: MoMoColors.primary.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isBalanceVisible = !_isBalanceVisible;
                            });
                          },
                          child: Row(
                            children: [
                              Text(
                                'Ví MoMo',
                                style: GoogleFonts.plusJakartaSans(
                                  color: MoMoColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _isBalanceVisible
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 14,
                                color: MoMoColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          balanceText,
                          style: GoogleFonts.plusJakartaSans(
                            color: MoMoColors.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => _showUpgradeDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MoMoColors.primary.withOpacity(0.1),
                        foregroundColor: MoMoColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        'Nâng cấp',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Grid/Row of 4 Quick Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildQuickActionItem(
                    icon: Icons.add_circle_outline,
                    label: 'Nạp tiền',
                    onTap: () => _navigateToTab('wallet'),
                  ),
                  _buildQuickActionItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Rút tiền',
                    onTap: () => _showWithdrawDialog(),
                  ),
                  _buildQuickActionItem(
                    icon: Icons.send_outlined,
                    label: 'Chuyển tiền',
                    onTap: () => _showTransferDialog(),
                  ),
                  _buildQuickActionItem(
                    icon: Icons.qr_code_scanner_outlined,
                    label: 'Quét mã',
                    onTap: () => _showQRScannerDialog(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: MoMoColors.primary,
                size: 26,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: MoMoColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Search Bar ---
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: MoMoColors.lightGray,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: MoMoColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Tìm dịch vụ, cửa hàng...',
          hintStyle: GoogleFonts.plusJakartaSans(
            color: MoMoColors.textSecondary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: MoMoColors.textSecondary,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          isDense: true,
        ),
      ),
    );
  }

  // --- Banner Carousel ---
  Widget _buildBannerCarousel() {
    return Container(
      margin: const EdgeInsets.all(16),
      height: 125,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: MoMoColors.primary.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Nhận 500k quà',
                          style: GoogleFonts.plusJakartaSans(
                            color: MoMoColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'An tâm thanh toán với gói bảo mật 5 lớp hàng đầu.',
                          style: GoogleFonts.plusJakartaSans(
                            color: MoMoColors.textSecondary,
                            fontSize: 11,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _showPromoClaimDialog(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: MoMoColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Nhận ngay',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuD6WjYGTW-fy9OOBIQIEHdmOQ-USFPQNP4hQ2xwKhMreZdPi0sHhAbRSCKZ6T8OrF7otch6jvLx1teBg5rdpdz-ZErDfCv6bv0j_UGl-bccRyd22B-xuVN94rt9pUd4gIL0K9c6vHGnnkiuaUI9VS6vWERsEtCCRA7tlNJ8rq0-GXsHe7YviZfsSymOdBZ5xoCWF8shXctuwBNkwB-SyvQPO2qXLKIWXDPTLX8Lhq2E92mcSr0F9NnLyjTFq_9m6HPLWlj0S2tmdIk',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.redeem, size: 48, color: MoMoColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: -10,
              bottom: -10,
              child: Opacity(
                opacity: 0.04,
                child: Icon(
                  Icons.card_giftcard,
                  size: 100,
                  color: MoMoColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Main Services Grid (4 Columns, 2 Rows) ---
  Widget _buildMainServicesGrid() {
    final services = [
      _ServiceItem(
        icon: Icons.phone_iphone_outlined,
        label: 'Nạp ĐT',
        bgColor: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF1976D2),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RechargeScreen()),
        ),
      ),
      _ServiceItem(
        icon: Icons.wallet_outlined,
        label: 'Ví của tôi',
        bgColor: const Color(0xFFF3E5F5),
        iconColor: const Color(0xFF7B1FA2),
        onTap: () => _navigateToTab('wallet'),
      ),
      _ServiceItem(
        icon: Icons.history_outlined,
        label: 'Lịch sử',
        bgColor: const Color(0xFFE8F5E9),
        iconColor: const Color(0xFF388E3C),
        onTap: () => _navigateToTab('history'),
      ),
      _ServiceItem(
        icon: Icons.receipt_long_outlined,
        label: 'Hóa đơn',
        bgColor: const Color(0xFFFFF3E0),
        iconColor: const Color(0xFFF57C00),
        onTap: () => _showInvoiceSimulator(),
      ),
      _ServiceItem(
        icon: Icons.signal_cellular_alt_outlined,
        label: 'Data 4G',
        bgColor: const Color(0xFFE0F7FA),
        iconColor: const Color(0xFF0097A7),
        onTap: () => _showDataPackageSimulator(),
      ),
      _ServiceItem(
        icon: Icons.flight_outlined,
        label: 'Du lịch',
        bgColor: const Color(0xFFFCE4EC),
        iconColor: const Color(0xFFC2185B),
        onTap: () => _showTravelBookingSimulator(),
      ),
      _ServiceItem(
        icon: Icons.movie_outlined,
        label: 'Xem phim',
        bgColor: const Color(0xFFEFEBE9),
        iconColor: const Color(0xFF5D4037),
        onTap: () => _showCinemaSimulator(),
      ),
      _ServiceItem(
        icon: Icons.health_and_safety_outlined,
        label: 'Bảo hiểm',
        bgColor: const Color(0xFFF1F8E9),
        iconColor: const Color(0xFF689F38),
        onTap: () => _showInsuranceSimulator(),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Dịch vụ chính',
                style: GoogleFonts.plusJakartaSans(
                  color: MoMoColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => _showAllServicesSimulator(),
                child: Text(
                  'Tất cả',
                  style: GoogleFonts.plusJakartaSans(
                    color: MoMoColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              return InkWell(
                onTap: service.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: service.bgColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        service.icon,
                        color: service.iconColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      service.label,
                      style: GoogleFonts.plusJakartaSans(
                        color: MoMoColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- Promotion Highlands Coffee Card ---
  Widget _buildPromotionCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: MoMoColors.primary.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: InkWell(
        onTap: () => _showPromotionDetails(),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 60,
                height: 60,
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuATeQbsa91V2BiAl84jnlUodwXceeCyyzcsFNoQ426IVI1z0shP-q71HWycGuobZv-IAZM9uM-pvp3YTliwfBsys7NYVGNkvSO-g709PuCHE8V_uW1HQsXnBg6E3C73IHGSZhJb5BL-DFJZ0ep9WvFTIsPRTD7MTjFf5iObwP81JFMcj0GuuItZnWIXDhVrGiGK5CHnTPUD45xlo5u8LgZu2C_4BCqQaA3DoVeLzjKSwj6JFUsE3qUXfVZVGQMnBHQ2VZSobFsoCwk',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.coffee, size: 36, color: Colors.brown),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ưu đãi hôm nay',
                    style: GoogleFonts.plusJakartaSans(
                      color: MoMoColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Giảm 50k khi thanh toán Highlands Coffee bằng MoMo',
                    style: GoogleFonts.plusJakartaSans(
                      color: MoMoColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: MoMoColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  // --- Recent Transactions List (Bento Box Integration) ---
  Widget _buildRecentTransactions() {
    return Consumer<WalletProvider>(
      builder: (context, wallet, _) {
        if (wallet.transactions.isEmpty) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 48,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chưa có giao dịch nào gần đây',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.grey[500],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final recentTx = wallet.transactions.take(3).toList();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Giao dịch gần đây',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _navigateToTab('history'),
                    child: Text(
                      'Xem tất cả',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: MoMoColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentTx.length,
                separatorBuilder: (context, index) => const Divider(height: 16, thickness: 0.5),
                itemBuilder: (context, index) {
                  final tx = recentTx[index];
                  return _buildTransactionTile(tx);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTransactionTile(Transaction tx) {
    final formatter = NumberFormat.currency(locale: 'vi_VN', symbol: '');
    
    // Type specific layouts
    IconData iconData = Icons.payment;
    Color iconBg = Colors.grey.shade100;
    Color iconColor = Colors.grey;
    String title = 'Thanh toán';
    String amountPrefix = '-';
    Color amountColor = MoMoColors.textPrimary;

    switch (tx.type) {
      case 'deposit':
        iconData = Icons.add_circle_outline;
        iconBg = const Color(0xFFE8F5E9);
        iconColor = const Color(0xFF388E3C);
        title = 'Nạp tiền vào ví';
        amountPrefix = '+';
        amountColor = const Color(0xFF388E3C);
        break;
      case 'withdraw':
        iconData = Icons.account_balance_wallet_outlined;
        iconBg = const Color(0xFFFFF3E0);
        iconColor = const Color(0xFFF57C00);
        title = 'Rút tiền';
        amountPrefix = '-';
        amountColor = const Color(0xFFBA1A1A);
        break;
      case 'recharge':
        iconData = Icons.phone_android_outlined;
        iconBg = const Color(0xFFE3F2FD);
        iconColor = const Color(0xFF1976D2);
        title = 'Nạp ĐT ${tx.phoneNumber}';
        amountPrefix = '-';
        amountColor = const Color(0xFFBA1A1A);
        break;
      case 'transfer':
        iconData = Icons.send_outlined;
        iconBg = const Color(0xFFF3E5F5);
        iconColor = const Color(0xFF7B1FA2);
        title = 'Chuyển tiền tới ${tx.phoneNumber}';
        amountPrefix = '-';
        amountColor = const Color(0xFFBA1A1A);
        break;
      case 'invoice':
        iconData = Icons.receipt_long_outlined;
        iconBg = const Color(0xFFFFEBEE);
        iconColor = const Color(0xFFC2185B);
        title = 'Thanh toán hóa đơn';
        amountPrefix = '-';
        amountColor = const Color(0xFFBA1A1A);
        break;
    }

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(iconData, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: MoMoColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(tx.timestamp),
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey[500],
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Text(
          '$amountPrefix${formatter.format(tx.amount).trim()}đ',
          style: GoogleFonts.plusJakartaSans(
            color: amountColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // --- Profile / "Tôi" Tab ---
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Upper Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: const NetworkImage(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuBI48-U6_tbqWqK6_ahuQ1Sw8HbBqw_lYLpyGMocehxpIf9hNoVmVJCCPHlmiZNME_rz3I2_ztO8scVzFCzUge4Xd5jF0m-86ELikA2B6dK0XDtFZbVbl-RGA2SeobWtNqsCcyUvrcFS-frNlWXJF18bUVdezB-ImlTP0NQ2-UViPZqCTY-D6HtjmDcjiKCL2syr5CJ-KyF2URPeQERDZvJX7Fgvr9dsS5MafgQCNw3WsWdyGPraupdVVqyVJkp56sm71UeBdvm6Z0',
                    ),
                    backgroundColor: Colors.grey[200],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Khang Huy',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Đã xác thực',
                          style: GoogleFonts.plusJakartaSans(
                            color: const Color(0xFF388E3C),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: MoMoColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Hạn mức VIP',
                          style: GoogleFonts.plusJakartaSans(
                            color: MoMoColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Profile Details Menu
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  _buildProfileMenuItem(
                    icon: Icons.shield_outlined,
                    title: 'Bảo mật tài khoản',
                    subtitle: 'Đang bảo vệ 5 lớp',
                    onTap: () => _showSecurityDialog(),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Cài đặt mã PIN',
                    subtitle: 'PIN mặc định: 123456',
                    onTap: () => _showSettingsDialog('Cài đặt mã PIN'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileMenuItem(
                    icon: Icons.help_outline_outlined,
                    title: 'Trung tâm trợ giúp',
                    subtitle: 'Hỗ trợ khách hàng 24/7',
                    onTap: () => _showSettingsDialog('Hỗ trợ trợ giúp'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildProfileMenuItem(
                    icon: Icons.info_outline,
                    title: 'Phiên bản ứng dụng',
                    subtitle: 'MoMo Simulation v3.12',
                    onTap: () => _showSettingsDialog('Thông tin ứng dụng'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Sign Out button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  _navigateToTab('home');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Đã chuyển về Trang chủ'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MoMoColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Đăng xuất / Về Trang chủ',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: MoMoColors.primary.withOpacity(0.06),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: MoMoColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: MoMoColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          color: MoMoColors.textSecondary,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20, color: MoMoColors.textSecondary),
      onTap: onTap,
    );
  }

  // --- Bottom Navigation Bar ---
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: MoMoColors.primary.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBottomNavItem(
                icon: Icons.home_filled,
                label: 'Trang chủ',
                isSelected: _selectedTab == 'home',
                onTap: () => _navigateToTab('home'),
              ),
              _buildBottomNavItem(
                icon: Icons.history_outlined,
                label: 'Lịch sử',
                isSelected: _selectedTab == 'history',
                onTap: () => _navigateToTab('history'),
              ),
              _buildBottomNavItem(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Ví của tôi',
                isSelected: _selectedTab == 'wallet',
                onTap: () => _navigateToTab('wallet'),
              ),
              _buildBottomNavItem(
                icon: Icons.person_outline,
                label: 'Tôi',
                isSelected: _selectedTab == 'profile',
                onTap: () => _navigateToTab('profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? MoMoColors.primary : MoMoColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 75,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  //     SIMULATOR MODALS & DIALOGS
  // ==========================================

  // Notification Modal Sheet
  void _showNotificationHistory(BuildContext context) {
    final wallet = context.read<WalletProvider>();
    final notifications = wallet.notificationService.notificationHistory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.65,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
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
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Thông báo',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      wallet.notificationService.clearHistory();
                      wallet.refresh();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_outline, color: MoMoColors.textSecondary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.notifications_none_outlined,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Không có thông báo nào',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final notif = notifications[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: MoMoColors.lightGray,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                notif['title'] ?? '',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: MoMoColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notif['body'] ?? '',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm').format(
                                  DateTime.parse(notif['timestamp'] ?? ''),
                                ),
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.grey[400],
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Withdraw simulation dialog
  void _showWithdrawDialog() {
    double selectedAmount = 50000;
    final amounts = [50000.0, 100000.0, 200000.0, 500000.0];
    final customAmountController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.account_balance_wallet_outlined, color: MoMoColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Rút tiền về Ngân hàng',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: MoMoColors.textPrimary,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chọn số tiền cần rút:',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: MoMoColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: amounts.map((amt) {
                        final isSelected = selectedAmount == amt && customAmountController.text.isEmpty;
                        return ChoiceChip(
                          label: Text('${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(amt).trim()}đ'),
                          selected: isSelected,
                          selectedColor: MoMoColors.primary.withOpacity(0.15),
                          checkmarkColor: MoMoColors.primary,
                          labelStyle: GoogleFonts.plusJakartaSans(
                            color: isSelected ? MoMoColors.primary : MoMoColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                          onSelected: (val) {
                            if (val) {
                              setDialogState(() {
                                selectedAmount = amt;
                                customAmountController.clear();
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hoặc nhập số tiền khác:',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13, color: MoMoColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: customAmountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: 'Nhập số tiền...',
                        hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12),
                        suffixText: 'đ',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onChanged: (val) {
                        setDialogState(() {
                          if (val.isNotEmpty) {
                            selectedAmount = double.tryParse(val) ?? 0;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Hủy', style: GoogleFonts.plusJakartaSans(color: MoMoColors.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedAmount <= 0) return;
                    Navigator.pop(context);

                    // Ask PIN dialog
                    final pinVerified = await showPinDialog(
                      context,
                      title: 'Xác nhận rút tiền',
                      subtitle: 'Nhập mã PIN để rút ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(selectedAmount).trim()} VNĐ',
                    );

                    if (!pinVerified || !mounted) return;

                    final provider = context.read<WalletProvider>();
                    final result = await provider.withdrawMoney(selectedAmount);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              Icon(
                                result['success'] ? Icons.check_circle : Icons.error,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(result['message'] ?? 'Thành công'),
                            ],
                          ),
                          backgroundColor: result['success'] ? MoMoColors.success : MoMoColors.error,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Xác nhận', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Transfer simulation dialog
  void _showTransferDialog() {
    final phoneController = TextEditingController();
    final amountController = TextEditingController();
    final messageController = TextEditingController(text: 'Chuyển tiền MoMo');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.send_outlined, color: MoMoColors.primary),
              const SizedBox(width: 8),
              Text(
                'Chuyển tiền MoMo',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: MoMoColors.textPrimary,
                ),
              ),
            ],
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Số điện thoại nhận',
                      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12),
                      hintText: 'Nhập số điện thoại...',
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    validator: (val) {
                      if (val == null || val.length < 10) {
                        return 'Số điện thoại không hợp lệ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Số tiền chuyển',
                      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12),
                      hintText: 'Nhập số tiền...',
                      suffixText: 'đ',
                      prefixIcon: const Icon(Icons.monetization_on_outlined),
                    ),
                    validator: (val) {
                      if (val == null || val.isEmpty || (double.tryParse(val) ?? 0) <= 0) {
                        return 'Vui lòng nhập số tiền lớn hơn 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: messageController,
                    decoration: InputDecoration(
                      labelText: 'Lời nhắn (không bắt buộc)',
                      labelStyle: GoogleFonts.plusJakartaSans(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Hủy', style: GoogleFonts.plusJakartaSans(color: MoMoColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(context);

                final phone = phoneController.text;
                final amount = double.tryParse(amountController.text) ?? 0;
                final message = messageController.text;

                // Ask PIN
                final pinVerified = await showPinDialog(
                  context,
                  title: 'Xác nhận chuyển tiền',
                  subtitle: 'Nhập mã PIN để chuyển ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(amount).trim()} VNĐ đến $phone',
                );

                if (!pinVerified || !mounted) return;

                final provider = context.read<WalletProvider>();
                final result = await provider.transferMoney(
                  phoneNumber: phone,
                  amount: amount,
                  message: message,
                );

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            result['success'] ? Icons.check_circle : Icons.error,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(result['message'] ?? 'Thành công'),
                        ],
                      ),
                      backgroundColor: result['success'] ? MoMoColors.success : MoMoColors.error,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: MoMoColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text('Chuyển', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  // QR Code Scanner simulation dialog
  void _showQRScannerDialog() {
    showDialog(
      context: context,
      builder: (context) {
        // Run internal simulation
        Future.delayed(const Duration(seconds: 2), () {
          if (!mounted) return;
          Navigator.pop(context); // Close scanner dialog

          // Show scan success payment confirmation dialog
          showDialog(
            context: context,
            builder: (context) {
              return AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                title: Row(
                  children: [
                    const Icon(Icons.payment, color: MoMoColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Hóa đơn Highlands Coffee',
                      style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Đơn vị nhận: Highlands Coffee Restaurant', style: GoogleFonts.plusJakartaSans(fontSize: 13)),
                    const SizedBox(height: 4),
                    Text('Mã thanh toán: HIGHLANDS-998822', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 12),
                    Text('Số tiền: 50.000 VNĐ', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: MoMoColors.primary)),
                    const SizedBox(height: 8),
                    Text('Khuyến mãi Highlands Coffee hôm nay: Giảm 50.000đ khi thanh toán qua MoMo!', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: MoMoColors.success, fontWeight: FontWeight.w600)),
                    const Divider(height: 24),
                    Text('Tổng thanh toán sau giảm giá: 0đ', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold)),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Hủy', style: GoogleFonts.plusJakartaSans(color: MoMoColors.textSecondary)),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      final pinVerified = await showPinDialog(
                        context,
                        title: 'Thanh toán hóa đơn',
                        subtitle: 'Nhập mã PIN để hoàn tất thanh toán Highlands Coffee 0 VNĐ',
                      );

                      if (!pinVerified || !mounted) return;

                      // Make a 0đ transaction simulation or just simulate success
                      final provider = context.read<WalletProvider>();
                      provider.notificationService.showNotification(
                        title: '🎉 Thanh toán Highlands Coffee thành công',
                        body: 'Đơn hàng Highlands Coffee đã được thanh toán 0 VNĐ (Áp dụng KM -50k)',
                      );
                      provider.refresh();

                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Thanh toán Highlands Coffee thành công!'),
                            backgroundColor: MoMoColors.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MoMoColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Thanh toán', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            },
          );
        });

        // The loading scan view dialog
        return AlertDialog(
          backgroundColor: Colors.black.withOpacity(0.85),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Container(
            height: 250,
            width: 250,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: 80,
                        ),
                      ),
                      Center(
                        child: SizedBox(
                          width: 80,
                          height: 2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: Colors.red),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Đang quét camera tìm mã QR...',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  '(Simulated: Tự động nhận diện QR Highlands Coffee sau 2s)',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Invoice payment simulator
  void _showInvoiceSimulator() {
    double amount = 145000;
    String invoiceType = 'Điện lực EVN';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, color: MoMoColors.primary),
                  const SizedBox(width: 8),
                  Text('Thanh toán Hóa đơn', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Chọn loại hóa đơn:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: MoMoColors.textSecondary)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: invoiceType,
                    isExpanded: true,
                    items: ['Điện lực EVN', 'Cấp nước Chợ Lớn', 'Internet Viettel', 'Truyền hình FPT'].map((type) {
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Text(type, style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() {
                          invoiceType = val;
                          if (val.contains('Điện')) {
                            amount = 352000;
                          } else if (val.contains('nước')) {
                            amount = 89000;
                          } else if (val.contains('Internet')) {
                            amount = 220000;
                          } else {
                            amount = 145000;
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Text('Mã khách hàng: KH-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text(
                    'Số tiền cần thanh toán:',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: MoMoColors.textSecondary),
                  ),
                  Text(
                    '${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(amount).trim()} VNĐ',
                    style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold, color: MoMoColors.primary),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Hủy', style: GoogleFonts.plusJakartaSans(color: MoMoColors.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    
                    // PIN check
                    final pinVerified = await showPinDialog(
                      context,
                      title: 'Xác nhận thanh toán',
                      subtitle: 'Nhập mã PIN để thanh toán hóa đơn $invoiceType ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(amount).trim()}đ',
                    );

                    if (!pinVerified || !mounted) return;

                    final provider = context.read<WalletProvider>();
                    if (provider.balance < amount) {
                      provider.notificationService.showLowBalanceWarning(currentBalance: provider.balance);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Số dư không đủ để thanh toán hóa đơn!'),
                            backgroundColor: MoMoColors.error,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                      return;
                    }

                    // Deduct and generate custom transaction
                    provider.withdrawMoney(amount); // Using withdraw simulation logic to deduct balance
                    // But replace the transaction in history with type invoice
                    final lastTx = provider.transactions.first;
                    final invoiceTx = Transaction(
                      id: lastTx.id,
                      type: 'invoice',
                      amount: amount,
                      phoneNumber: invoiceType,
                      timestamp: lastTx.timestamp,
                      status: 'success',
                    );
                    provider.transactions[0] = invoiceTx;
                    provider.notificationService.showNotification(
                      title: '🎉 Thanh toán hóa đơn thành công',
                      body: 'Đã thanh toán hóa đơn $invoiceType số tiền ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(amount).trim()} VNĐ',
                    );
                    provider.refresh();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Thanh toán hóa đơn $invoiceType thành công!'),
                          backgroundColor: MoMoColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Thanh toán', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Data 4G Packages Simulator
  void _showDataPackageSimulator() {
    double selectedPrice = 10000;
    String selectedPkg = 'Gói ST10K - 2GB/ngày';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.signal_cellular_alt_outlined, color: MoMoColors.primary),
                  const SizedBox(width: 8),
                  Text('Mua gói Data 4G', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Chọn gói data tốc độ cao:', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: MoMoColors.textSecondary)),
                  const SizedBox(height: 8),
                  ListTile(
                    title: Text('Gói ST10K', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('2GB Data dùng đến 24h ngày đăng ký', style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                    trailing: Text('10.000đ', style: GoogleFonts.plusJakartaSans(color: MoMoColors.primary, fontWeight: FontWeight.bold)),
                    selected: selectedPrice == 10000,
                    selectedTileColor: MoMoColors.primary.withOpacity(0.05),
                    onTap: () {
                      setDialogState(() {
                        selectedPrice = 10000;
                        selectedPkg = 'Gói ST10K - 2GB';
                      });
                    },
                  ),
                  ListTile(
                    title: Text('Gói ST15K', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('3GB Data dùng trong 3 ngày', style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                    trailing: Text('15.000đ', style: GoogleFonts.plusJakartaSans(color: MoMoColors.primary, fontWeight: FontWeight.bold)),
                    selected: selectedPrice == 15000,
                    selectedTileColor: MoMoColors.primary.withOpacity(0.05),
                    onTap: () {
                      setDialogState(() {
                        selectedPrice = 15000;
                        selectedPkg = 'Gói ST15K - 3GB';
                      });
                    },
                  ),
                  ListTile(
                    title: Text('Gói ST30K', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('7GB Data dùng trong 7 ngày', style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                    trailing: Text('30.000đ', style: GoogleFonts.plusJakartaSans(color: MoMoColors.primary, fontWeight: FontWeight.bold)),
                    selected: selectedPrice == 30000,
                    selectedTileColor: MoMoColors.primary.withOpacity(0.05),
                    onTap: () {
                      setDialogState(() {
                        selectedPrice = 30000;
                        selectedPkg = 'Gói ST30K - 7GB';
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Hủy', style: GoogleFonts.plusJakartaSans(color: MoMoColors.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);

                    final pinVerified = await showPinDialog(
                      context,
                      title: 'Xác nhận mua Data',
                      subtitle: 'Nhập mã PIN để thanh toán mua $selectedPkg giá ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(selectedPrice).trim()}đ',
                    );

                    if (!pinVerified || !mounted) return;

                    final provider = context.read<WalletProvider>();
                    if (provider.balance < selectedPrice) {
                      provider.notificationService.showLowBalanceWarning(currentBalance: provider.balance);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Số dư không đủ!'), backgroundColor: MoMoColors.error),
                        );
                      }
                      return;
                    }

                    provider.withdrawMoney(selectedPrice); // deduct balance
                    final lastTx = provider.transactions.first;
                    final dataTx = Transaction(
                      id: lastTx.id,
                      type: 'invoice',
                      amount: selectedPrice,
                      phoneNumber: 'Mua gói Data $selectedPkg',
                      timestamp: lastTx.timestamp,
                      status: 'success',
                    );
                    provider.transactions[0] = dataTx;
                    provider.notificationService.showNotification(
                      title: '🎉 Mua Data 4G thành công',
                      body: 'Đăng ký thành công $selectedPkg. Đã trừ ${NumberFormat.currency(locale: 'vi_VN', symbol: '').format(selectedPrice).trim()}đ trong tài khoản.',
                    );
                    provider.refresh();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Đăng ký $selectedPkg thành công!'), backgroundColor: MoMoColors.success),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MoMoColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('Mua ngay', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Simulated upgrade modal
  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.verified_user_outlined, color: MoMoColors.success),
            const SizedBox(width: 8),
            Text('Nâng cấp Tài khoản', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.stars, color: MoMoColors.warning, size: 72),
            const SizedBox(height: 16),
            Text(
              'Xin chúc mừng!',
              style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: MoMoColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              'Hồ sơ của bạn đã đạt điều kiện để nâng cấp lên Hạn mức VIP (Số dư tối đa 100.000.000đ, miễn phí phí rút tiền ngân hàng).',
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: MoMoColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final provider = context.read<WalletProvider>();
              provider.notificationService.showNotification(
                title: '🎉 Nâng cấp VIP thành công',
                body: 'Hạn mức giao dịch của bạn đã nâng lên 100.000.000đ/giao dịch.',
              );
              provider.refresh();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text('Nhận ngay miễn phí', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Simulated promo claim modal
  void _showPromoClaimDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.redeem, color: MoMoColors.primary),
            const SizedBox(width: 8),
            Text('Nhận Hộp Quà 500k', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Text(
          'Chúc mừng bạn đã nhận thành công Hộp Quà Bảo Mật trị giá 500.000đ (Bao gồm voucher giảm giá Highlands Coffee, thanh toán điện nước và CGV Cinema). Hãy kiểm tra trong mục Ưu đãi / Hộp thư của bạn.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final provider = context.read<WalletProvider>();
              provider.notificationService.showNotification(
                title: '🎁 Hộp quà 500k bảo mật đã mở',
                body: 'Bạn đã nhận 3 voucher giảm giá Highlands, Evn, CGV. Hạn sử dụng: 30 ngày.',
              );
              provider.refresh();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('Đóng', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Simulated Promotion Details (Highlands Coffee)
  void _showPromotionDetails() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.local_offer_outlined, color: MoMoColors.primary),
            const SizedBox(width: 8),
            Text('Khuyến mãi Highlands Coffee', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                'https://lh3.googleusercontent.com/aida-public/AB6AXuATeQbsa91V2BiAl84jnlUodwXceeCyyzcsFNoQ426IVI1z0shP-q71HWycGuobZv-IAZM9uM-pvp3YTliwfBsys7NYVGNkvSO-g709PuCHE8V_uW1HQsXnBg6E3C73IHGSZhJb5BL-DFJZ0ep9WvFTIsPRTD7MTjFf5iObwP81JFMcj0GuuItZnWIXDhVrGiGK5CHnTPUD45xlo5u8LgZu2C_4BCqQaA3DoVeLzjKSwj6JFUsE3qUXfVZVGQMnBHQ2VZSobFsoCwk',
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text('Nội dung ưu đãi:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(
              '- Giảm ngay 50.000 VNĐ cho hóa đơn từ 100.000 VNĐ tại tất cả chi nhánh Highlands Coffee toàn quốc.\n- Thời gian áp dụng: Thứ hai - Chủ nhật hàng tuần.\n- Hình thức áp dụng: Quét mã QR code trên máy POS hoặc thanh toán trực tiếp qua ví MoMo.',
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: MoMoColors.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('Nhận Voucher', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Simulated Chat dialog
  void _showMockChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.chat_bubble_outline, color: MoMoColors.primary),
            const SizedBox(width: 8),
            Text('Trợ lý ảo MoMo (Simulated)', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MoMoColors.lightGray,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                'Xin chào! Tôi có thể giúp gì cho bạn hôm nay?\n\n- Mã PIN mặc định để giao dịch: 123456\n- Số dư có thể nạp thêm trong tab "Ví của tôi"',
                style: GoogleFonts.plusJakartaSans(fontSize: 13, color: MoMoColors.textPrimary),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('Đóng', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Service Simulation triggers
  void _showTravelBookingSimulator() {
    _showMockFeatureDialog('Du lịch & Đặt vé', 'Simulate đặt vé máy bay, vé tàu hỏa, phòng khách sạn giá rẻ. Đang kết nối API Bamboo Airways & Vietnam Airlines.');
  }

  void _showCinemaSimulator() {
    _showMockFeatureDialog('Xem phim CGV / Lotte', 'Simulate mua vé xem phim bom tấn, chọn chỗ ngồi rạp chiếu phim CGV. Kết nối ví MoMo thanh toán giảm 20k.');
  }

  void _showInsuranceSimulator() {
    _showMockFeatureDialog('Bảo hiểm sức khỏe', 'Simulate tham khảo các gói bảo hiểm xe máy, bảo hiểm tai nạn cá nhân Liberty. Thanh toán tiện lợi chỉ từ 50k/năm.');
  }

  void _showAllServicesSimulator() {
    _showMockFeatureDialog('Tất cả dịch vụ MoMo', 'Hiển thị hơn 500+ dịch vụ tiện ích của Siêu ứng dụng MoMo: Chuyển tiền, Nạp tiền, Thanh toán hóa đơn, Du lịch, Mua sắm Tiki/Lazada, Quyên góp từ thiện Heo Đất MoMo.');
  }

  void _showSecurityDialog() {
    _showMockFeatureDialog('Bảo mật tài khoản', 'Tài khoản MoMo của bạn được mã hóa và bảo mật bởi tổ chức bảo mật quốc tế PCI DSS Level 1 hàng đầu thế giới.');
  }

  void _showSettingsDialog(String title) {
    _showMockFeatureDialog(title, 'Chức năng đang được giả lập. Mã PIN hiện tại mặc định là: 123456.');
  }

  void _showMockFeatureDialog(String title, String description) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Text(description, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: MoMoColors.textSecondary)),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: MoMoColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text('Đóng', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _ServiceItem {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  _ServiceItem({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });
}

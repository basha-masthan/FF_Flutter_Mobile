import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'profile_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../auth/auth_provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfile();
    });
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd-MM-yyyy HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('WALLET & REWARDS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = provider.profile ?? {};
          final totalBalance = (user['walletBalance'] ?? 0).toDouble();
          final depositBalance = (user['depositBalance'] ?? 0).toDouble();
          final winningBalance = (user['winningBalance'] ?? 0).toDouble();

          return RefreshIndicator(
            onRefresh: () => provider.fetchProfile(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Action Buttons (Deposit/Withdraw)
                  Row(
                    children: [
                      _buildMainActionBtn('DEPOSIT', Icons.add, Colors.green, () {}),
                      const SizedBox(width: 16),
                      _buildMainActionBtn('WITHDRAW', Icons.remove, Colors.orange, () {}),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Total Balance Card
                  _buildBalanceCard(
                    title: 'Total Balance',
                    amount: totalBalance,
                    icon: Icons.account_balance_wallet,
                    isMain: true,
                  ),
                  const SizedBox(height: 16),

                  // Two small cards
                  Row(
                    children: [
                      _buildBalanceCard(
                        title: 'Deposit Amount',
                        amount: depositBalance,
                        icon: Icons.credit_card,
                        subtitle: 'From deposits',
                      ),
                      const SizedBox(width: 16),
                      _buildBalanceCard(
                        title: 'Winning Amount',
                        amount: winningBalance,
                        icon: Icons.emoji_events,
                        subtitle: 'From tournaments',
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  const Row(
                    children: [
                      Icon(Icons.history, color: AppColors.primary),
                      SizedBox(width: 10),
                      Text('TRANSACTION HISTORY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  _buildTransactionList(provider.transactions),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMainActionBtn(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildBalanceCard({required String title, required double amount, required IconData icon, String? subtitle, bool isMain = false}) {
    return Expanded(
      flex: isMain ? 1 : 1,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isMain ? null : AppColors.surface,
          gradient: isMain ? AppColors.primaryGradient : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: isMain ? Colors.white70 : AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(color: isMain ? Colors.white70 : Colors.grey, fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: TextStyle(
                color: isMain ? Colors.white : Colors.white,
                fontSize: isMain ? 32 : 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionList(List<dynamic> transactions) {
    if (transactions.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        child: const Text('No transactions yet', style: TextStyle(color: Colors.grey)),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final tx = transactions[index];
        final type = tx['type']?.toString().toLowerCase() ?? '';
        final isCredit = type == 'credit' || type == 'deposit' || type == 'winning';
        final amount = (tx['amount'] ?? 0).toDouble();
        final date = _formatDate(tx['date'] ?? tx['createdAt']);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isCredit ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                child: Icon(isCredit ? Icons.add : Icons.remove, color: isCredit ? Colors.green : Colors.red),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx['description'] ?? 'Transaction', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(date, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  ],
                ),
              ),
              Text(
                '${isCredit ? '+' : '-'}₹${amount.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold, color: isCredit ? Colors.green : Colors.red, fontSize: 16),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'profile_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../auth/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with AutomaticKeepAliveClientMixin {
  final Razorpay _razorpay = Razorpay();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchProfile();
    });
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final success = await context.read<ProfileProvider>().verifyPayment({
        'razorpay_payment_id': response.paymentId,
        'razorpay_order_id': response.orderId,
        'razorpay_signature': response.signature,
      });

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment Successful!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Verification failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Payment Failed: ${response.message}'), backgroundColor: Colors.red),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('External Wallet: ${response.walletName}'), backgroundColor: Colors.blue),
    );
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
        title: const Text('PROFILE & WALLET', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.profile == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final user = provider.profile ?? {};
          if (user.isEmpty && !provider.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Could not load profile data'),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: () => provider.fetchProfile(), child: const Text('RETRY')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchProfile(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildUserInfo(user),
                  const SizedBox(height: 30),
                  
                  // Wallet Section
                  const Text('WALLET OVERVIEW', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 15),
                  _buildWalletCards(user),
                  const SizedBox(height: 20),
                  _buildActionButtons(),
                  
                  const SizedBox(height: 35),
                  
                  // Transactions Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('RECENT TRANSACTIONS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      TextButton(onPressed: () {}, child: const Text('VIEW ALL', style: TextStyle(fontSize: 12))),
                    ],
                  ),
                  _buildTransactionList(provider.transactions),
                  
                  const SizedBox(height: 30),
                  
                  // Joined Tournaments Snapshot
                  const Text('MY RECENT MATCHES', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 15),
                  _buildTournamentList(provider.myTournaments),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserInfo(Map<String, dynamic> user) {
    final name = user['fullname'] ?? user['name'] ?? 'Free Fire Player';
    final email = user['email'] ?? 'Not available';
    
    return Row(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: AppColors.primary,
          child: Text(name[0].toUpperCase(), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(email, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit_note),
          onPressed: () {},
        )
      ],
    );
  }

  Widget _buildWalletCards(Map<String, dynamic> user) {
    // Exact mapping from your backend response
    final double deposit = (user['depositAmount'] ?? 0).toDouble();
    final double winning = (user['winningAmount'] ?? 0).toDouble();
    
    // Total is calculated if not explicitly provided
    final double total = (user['walletBalance'] ?? (deposit + winning)).toDouble();

    return Column(
      children: [
        // Total Balance (Main Card)
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('TOTAL BALANCE', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('₹${total.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                ],
              ),
              const Icon(Icons.account_balance_wallet, color: Colors.white24, size: 60),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Deposit & Winning Row
        Row(
          children: [
            _buildSmallBalanceCard('DEPOSIT', deposit, Icons.payments_outlined, Colors.blue),
            const SizedBox(width: 16),
            _buildSmallBalanceCard('WINNING', winning, Icons.emoji_events_outlined, Colors.amber),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallBalanceCard(String title, double amount, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            Text('₹${amount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildActionBtn('ADD CASH', Icons.add_circle, Colors.green, onTap: _showAddCashDialog),
        const SizedBox(width: 16),
        _buildActionBtn('WITHDRAW', Icons.arrow_circle_up, Colors.orange, onTap: _showWithdrawDialog),
      ],
    );
  }

  Widget _buildActionBtn(String label, IconData icon, Color color, {required VoidCallback onTap}) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.1),
          foregroundColor: color,
          elevation: 0,
          side: BorderSide(color: color.withOpacity(0.5)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showAddCashDialog() {
    final amountController = TextEditingController();
    bool isPreparing = false;
    Map<String, dynamic>? preparedOrder;
    String? rzpKey;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 30, left: 30, right: 30, top: 30),
            decoration: const BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('ADD CASH', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    if (preparedOrder != null) 
                      Chip(
                        label: const Text('READY', style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold)), 
                        backgroundColor: Colors.green.withOpacity(0.1),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  preparedOrder == null 
                  ? 'Enter amount to deposit into your wallet.' 
                  : 'Order prepared! Click below to complete your payment.', 
                  style: const TextStyle(color: Colors.grey)
                ),
                const SizedBox(height: 25),
                if (preparedOrder == null)
                  TextField(
                    controller: amountController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      prefixText: '₹ ',
                      labelText: 'AMOUNT',
                      hintText: 'e.g. 100',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(15)),
                    child: Column(
                      children: [
                        const Text('TO PAY', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text('₹${amountController.text}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        const SizedBox(height: 5),
                        Text('Order ID: ${preparedOrder!['id'] ?? '...'}', style: const TextStyle(color: Colors.white24, fontSize: 10)),
                      ],
                    ),
                  ),
                const SizedBox(height: 25),
                ElevatedButton(
                  onPressed: isPreparing ? null : () async {
                    if (preparedOrder == null) {
                      // Step 1: Prepare Order
                      final amount = double.tryParse(amountController.text.trim());
                      if (amount == null || amount < 1) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a valid amount')));
                        return;
                      }
                      
                      setModalState(() => isPreparing = true);
                      try {
                        final provider = context.read<ProfileProvider>();
                        rzpKey = await provider.getRazorpayKey();
                        preparedOrder = await provider.createOrder(amount);
                        setModalState(() => isPreparing = false);
                      } catch (e) {
                        setModalState(() => isPreparing = false);
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                      }
                    } else {
                      // Step 2: Open Razorpay (Direct Click - No Await here)
                      Navigator.pop(context);
                      _launchRazorpay(double.parse(amountController.text), rzpKey!, preparedOrder!);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 60), 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    backgroundColor: preparedOrder != null ? Colors.green : AppColors.primary,
                  ),
                  child: isPreparing 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(
                        preparedOrder == null ? 'PREPARE PAYMENT' : 'PAY NOW', 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                      ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }

  void _launchRazorpay(double amount, String key, Map<String, dynamic> order) {
    try {
      final user = context.read<ProfileProvider>().profile ?? {};
      final orderId = order['id'] ?? order['order_id'] ?? order['orderId'];

      if (orderId == null) throw 'Invalid Order ID from server';

      final options = {
        'key': key,
        'amount': (amount * 100).toInt(),
        'name': 'Winzone Arena',
        'order_id': orderId,
        'currency': 'INR',
        'description': 'Wallet Deposit',
        'prefill': {
          'contact': user['phone'] ?? user['mobile'] ?? '',
          'email': user['email'] ?? '',
        },
        'theme': {'color': '#6366f1'}
      };

      debugPrint('Triggering Razorpay Overlay...');
      _razorpay.open(options);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error launching payment: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Widget _buildTransactionList(List<dynamic> transactions) {
    if (transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        alignment: Alignment.center,
        child: const Text('No transactions found', style: TextStyle(color: Colors.grey)),
      );
    }

    return Column(
      children: transactions.take(5).map((tx) {
        final type = tx['type']?.toString().toLowerCase() ?? '';
        final isCredit = type == 'credit' || type == 'deposit' || type == 'winning' || type == 'referral';
        final amount = (tx['amount'] ?? 0).toDouble();
        final date = _formatDate(tx['date'] ?? tx['createdAt']);

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(isCredit ? Icons.add : Icons.remove, color: isCredit ? Colors.green : Colors.red, size: 16),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx['description'] ?? 'Transaction', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(date, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
              ),
              Text(
                '${isCredit ? '+' : '-'}₹${amount.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold, color: isCredit ? Colors.green : Colors.red),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTournamentList(List<dynamic> tournaments) {
    if (tournaments.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        alignment: Alignment.center,
        child: const Text('No matches joined yet', style: TextStyle(color: Colors.grey)),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tournaments.length,
        itemBuilder: (context, index) {
          final t = tournaments[index];
          final banner = t['banner'] ?? 'ff1.jpg';
          return Container(
            width: 220,
            margin: const EdgeInsets.only(right: 15, bottom: 5),
            decoration: BoxDecoration(
              color: AppColors.surface, 
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5)],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                  child: Image.network(
                    '${ApiConstants.imgBaseUrl}$banner',
                    width: 80, height: 110, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(width: 80, color: Colors.grey),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t['tournamentId'] ?? 'Tournament', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Text('Earnings: ₹${t['winningAmount'] ?? t['winnings'] ?? t['amount'] ?? 0}', style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('Status: ${t['status'] ?? 'UPCOMING'}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  void _showWithdrawDialog() {
    final amountController = TextEditingController();
    final upiController = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 30, left: 30, right: 30, top: 30),
        decoration: const BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('WITHDRAW CASH', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Enter amount and your UPI ID to withdraw.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 25),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixText: '₹ ',
                labelText: 'AMOUNT',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: upiController,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: 'UPI ID',
                hintText: 'e.g. yourname@okaxis',
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                final amountStr = amountController.text.trim();
                final upiId = upiController.text.trim();
                final amount = double.tryParse(amountStr);
                
                if (amount == null || amount < 10) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimum withdrawal is ₹10')));
                  return;
                }
                if (upiId.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter UPI ID')));
                  return;
                }

                try {
                  final success = await context.read<ProfileProvider>().withdraw(amount, upiId);
                  if (success && mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Withdrawal request submitted!'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
              ),
              child: const Text('SUBMIT REQUEST', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

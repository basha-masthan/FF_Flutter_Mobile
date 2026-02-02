import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'tournament_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../profile/profile_provider.dart';

class TournamentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> tournament;

  const TournamentDetailsScreen({super.key, required this.tournament});

  @override
  State<TournamentDetailsScreen> createState() => _TournamentDetailsScreenState();
}

class _TournamentDetailsScreenState extends State<TournamentDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.tournament['_id'] != null) {
        context.read<TournamentProvider>().checkRegistration(widget.tournament['_id']);
      }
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
    final t = widget.tournament;
    final id = t['tournamentId'] ?? 'Tournament';
    final banner = t['banner'] ?? 'ff1.jpg';
    final entryFee = t['entryFee'] ?? 0;
    
    // Calculate layout for boxes
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 800;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: isWide ? 350 : 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    '${ApiConstants.imgBaseUrl}$banner',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: Colors.grey),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [AppColors.background, Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(id, style: TextStyle(fontSize: isWide ? 40 : 28, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            const Text('Official Tournament', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                      _buildPriceTag(entryFee),
                    ],
                  ),
                  const SizedBox(height: 30),
                  _buildRegistrationStatus(),
                  const SizedBox(height: 30),
                  const Text('TOURNAMENT INFO', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 15),
                  _buildInfoGrid(t),
                  const SizedBox(height: 35),
                  const Text('RULES & REGULATIONS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                    child: Text(
                      t['rules'] ?? '1. No hacking or cheating.\n2. Respect all participants.\n3. Tournament decisions are final.\n4. Join room 10 mins before start.',
                      style: const TextStyle(color: Colors.white70, height: 1.6, fontSize: 14),
                    ),
                  ),
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomBar(),
    );
  }

  Widget _buildPriceTag(dynamic fee) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.primary.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          const Text('ENTRY', style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
          Text('₹$fee', style: const TextStyle(color: AppColors.primary, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(Map<String, dynamic> t) {
    final startTime = _formatDate(t['startTime']);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 250,
        mainAxisSpacing: 15,
        crossAxisSpacing: 15,
        mainAxisExtent: 100, // Fixed height to prevent "large boxes"
      ),
      children: [
        _buildInfoCard(Icons.emoji_events, 'WIN PRIZE', '₹${t['winningFee'] ?? 0}', Colors.amber),
        _buildInfoCard(Icons.access_time_filled, 'START TIME', startTime, Colors.blue),
        _buildInfoCard(Icons.people_alt, 'TEAM SIZE', t['teamSize']?.toString().toUpperCase() ?? 'SOLO', Colors.green),
        _buildInfoCard(Icons.map, 'MAP', t['map']?.toString().toUpperCase() ?? 'BERMUDA', Colors.orange),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildRegistrationStatus() {
    return Consumer<TournamentProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const SizedBox.shrink();
        if (provider.registration == null) return const SizedBox.shrink();

        final reg = provider.registration!;
        // Handle potential nesting and different keys
        final gameId = reg['freeFireId'] ?? reg['gameId'] ?? 
                      (reg['data'] != null ? (reg['data']['freeFireId'] ?? reg['data']['gameId']) : null) ?? 
                      'N/A';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified, color: Colors.green, size: 30),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('REGISTERED SUCCESSFULLY', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                    Text('Game ID: $gameId', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Consumer<TournamentProvider>(
      builder: (context, provider, _) {
        final isReg = provider.registration != null;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
          ),
          child: ElevatedButton(
            onPressed: isReg ? null : () => _showRegistrationDialog(),
            style: ElevatedButton.styleFrom(
              backgroundColor: isReg ? Colors.grey.withOpacity(0.2) : AppColors.primary,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              disabledBackgroundColor: Colors.grey.withOpacity(0.1),
            ),
            child: Text(
              isReg ? 'ALREADY JOINED' : 'JOIN TOURNAMENT',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  void _showRegistrationDialog() {
    final gameIdController = TextEditingController();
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
            const Text('Enter Game Details', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Verify your Free Fire UID before submitting.', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 25),
            TextField(
              controller: gameIdController,
              autofocus: true,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                labelText: 'FREE FIRE UID (GAME ID)',
                hintText: 'e.g. 123456789',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                filled: true,
                fillColor: AppColors.background,
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                final gameId = gameIdController.text.trim();
                if (gameId.isEmpty) return;
                try {
                  await context.read<TournamentProvider>().register(widget.tournament['_id'], {
                    'freeFireId': gameId,
                    'termsAccepted': true,
                  });
                  if (mounted) {
                    // Update My Matches list immediately
                    context.read<ProfileProvider>().fetchProfile();
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                }
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              child: const Text('CONFIRM & REGISTER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

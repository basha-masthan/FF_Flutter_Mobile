import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../profile/profile_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../tournaments/tournament_details_screen.dart';

class MyMatchesScreen extends StatefulWidget {
  const MyMatchesScreen({super.key});

  @override
  State<MyMatchesScreen> createState() => _MyMatchesScreenState();
}

class _MyMatchesScreenState extends State<MyMatchesScreen> with AutomaticKeepAliveClientMixin {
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MY TOURNAMENTS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ProfileProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.myTournaments.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.myTournaments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), shape: BoxShape.circle),
                    child: const Icon(Icons.sports_esports, size: 100, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  const Text('No matches joined yet', style: TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('Register for a tournament to see it here.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      // Navigate back or use Tab controller
                    },
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)),
                    child: const Text('START COMPETING'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchProfile(),
            child: isWide 
                ? GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 600,
                      mainAxisSpacing: 25,
                      crossAxisSpacing: 25,
                      mainAxisExtent: 420, // Further increased to prevent overflow on Web
                    ),
                    itemCount: provider.myTournaments.length,
                    itemBuilder: (context, index) => _buildMatchTicket(provider.myTournaments[index]),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: provider.myTournaments.length,
                    itemBuilder: (context, index) => _buildMatchTicket(provider.myTournaments[index]),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildMatchTicket(Map<String, dynamic> match) {
    final id = match['tournamentId'] ?? 'Tournament';
    final banner = match['banner'] ?? 'ff1.jpg';
    final status = match['status']?.toString().toUpperCase() ?? 'UPCOMING';
    final startTime = _formatDate(match['startTime']);
    
    // Exhastive check for Game ID
    String playerGameId = 'N/A';
    if (match['freeFireId'] != null) {
      playerGameId = match['freeFireId'].toString();
    } else if (match['gameId'] != null) {
      playerGameId = match['gameId'].toString();
    } else if (match['uid'] != null) {
      playerGameId = match['uid'].toString();
    } else if (match['player_id'] != null) {
      playerGameId = match['player_id'].toString();
    } else if (match['registration'] != null) {
      final r = match['registration'];
      playerGameId = (r['freeFireId'] ?? r['gameId'] ?? r['uid'] ?? 'N/A').toString();
    } else if (match['userRegistration'] != null) {
      final r = match['userRegistration'];
      playerGameId = (r['freeFireId'] ?? r['gameId'] ?? r['uid'] ?? 'N/A').toString();
    } else if (match['data'] != null && match['data'] is Map) {
      final d = match['data'];
      playerGameId = (d['freeFireId'] ?? d['gameId'] ?? d['uid'] ?? 'N/A').toString();
    }
    
    // If still N/A, try searching all values for a pattern (last resort)
    if (playerGameId == 'N/A' || playerGameId == 'null') {
      playerGameId = 'N/A';
    }

    // --- REVISED WINNINGS LOGIC: Track from Transactions ---
    dynamic winnings = 0;
    final provider = context.read<ProfileProvider>();
    
    // Look specifically for transactions containing this tournament ID (e.g. BF8736)
    for (var tx in provider.transactions) {
      final description = (tx['description'] ?? tx['note'] ?? '').toString();
      if (description.contains(id)) {
        winnings = tx['amount'] ?? 0;
        break; // Found the adjustment
      }
    }

    // Fallback if no transaction found (keeping previous deep search just in case)
    if (winnings == 0) {
      winnings = match['winningAmount'] ?? match['winnings'] ?? match['winning_amount'] ?? 0;
      if (winnings == 0) {
        final reg = match['registration'] ?? match['userRegistration'] ?? match['data'];
        if (reg != null && reg is Map) {
          winnings = reg['winningAmount'] ?? reg['winnings'] ?? reg['winning_amount'] ?? 0;
        }
      }
    }
    
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => TournamentDetailsScreen(tournament: match)),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Section
              SizedBox(
                height: 160,
                child: Stack(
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
                          colors: [AppColors.surface, Colors.transparent],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 15,
                      right: 15,
                      child: _buildStatusBadge(status),
                    ),
                    Positioned(
                      bottom: 15,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(id, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(Icons.calendar_month, size: 14, color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(startTime, style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Details Grid
              Padding(
                padding: const EdgeInsets.all(20),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      _buildInfoBlock('GAME UID', playerGameId, Icons.person_search),
                      const VerticalDivider(color: Colors.white10, width: 30),
                      _buildInfoBlock('RANKING', match['rank']?.toString() ?? 'TBD', Icons.leaderboard),
                      const VerticalDivider(color: Colors.white10, width: 30),
                      _buildInfoBlock('EARNINGS', '₹$winnings', Icons.payments, color: Colors.green),
                    ],
                  ),
                ),
              ),
              
              // Room Details Section (Premium Look)
              if (match['roomId'] != null || match['roomPassword'] != null)
                Container(
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildRoomItem('ROOM ID', match['roomId']?.toString() ?? 'PENDING'),
                      _buildRoomItem('PASSWORD', match['roomPassword']?.toString() ?? 'PENDING'),
                    ],
                  ),
                ),
                
              const SizedBox(height: 5),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.green;
    if (status == 'LIVE') color = Colors.red;
    if (status == 'COMPLETED') color = Colors.blue;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == 'LIVE') const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.circle, size: 8, color: Colors.white)),
          Text(status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildInfoBlock(String label, String value, IconData icon, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label, 
                  style: const TextStyle(color: Colors.grey, fontSize: 8, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value, 
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color ?? Colors.white), 
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRoomItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

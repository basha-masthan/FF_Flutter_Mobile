import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'home_provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/api_constants.dart';
import '../tournaments/tournament_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().fetchData();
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

  // Grouping logic similar to web app
  Map<String, List<dynamic>> _groupTournaments(List<dynamic> tournaments) {
    final Map<String, List<dynamic>> groups = {};
    for (var t in tournaments) {
      final id = t['tournamentId']?.toString() ?? '';
      String prefix = 'OTHER';
      if (id.startsWith('CSD')) prefix = 'CSD';
      else if (id.startsWith('CSS')) prefix = 'CSS';
      else if (id.startsWith('CSQ')) prefix = 'CSQ';
      else if (id.startsWith('LS')) prefix = 'LS';
      else if (id.startsWith('LD')) prefix = 'LD';
      else if (id.startsWith('BF')) prefix = 'BF';
      
      groups.putIfAbsent(prefix, () => []).add(t);
    }
    return groups;
  }

  Map<String, String> _getGroupTitle(String prefix) {
    switch (prefix) {
      case 'CSD': return {'title': 'Clash Squad Duo', 'subtitle': 'Team up in 2v2 battles'};
      case 'CSS': return {'title': 'Clash Squad Solo', 'subtitle': '1vs1 competitive matches'};
      case 'CSQ': return {'title': 'Clash Squad Squad', 'subtitle': 'Large team battles (4v4/6v6)'};
      case 'LS': return {'title': 'Lone Wolf Solo', 'subtitle': 'Individual 1vs1 challenges'};
      case 'LD': return {'title': 'Lone Wolf Duo', 'subtitle': 'Strategic 2v2 gameplay'};
      case 'BF': return {'title': 'Battle Field', 'subtitle': '48-player battle royale'};
      default: return {'title': 'Special Tournaments', 'subtitle': 'Unique gaming experiences'};
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('WINZONE ARENA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<HomeProvider>().fetchData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              _buildGroupedSections(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          Text('Available Tournaments', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('Choose your battle and join the competition', style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }


  Widget _buildGroupedSections() {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.tournaments.isEmpty) {
          return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
        }
        
        final groups = _groupTournaments(provider.tournaments);
        if (groups.isEmpty) return const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('No tournaments found')));

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: groups.length,
          itemBuilder: (context, index) {
            String prefix = groups.keys.elementAt(index);
            List<dynamic> groupItems = groups[prefix]!;
            final info = _getGroupTitle(prefix);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(info['title']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      Text(info['subtitle']!, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ),
                SizedBox(
                  height: 420, // Increased height to prevent overflow
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: groupItems.length,
                    itemBuilder: (context, idx) => _buildTournamentCard(groupItems[idx]),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTournamentCard(Map<String, dynamic> t) {
    final id = t['tournamentId'] ?? 'Tournament';
    final banner = t['banner'] ?? 'ff1.jpg';
    
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Image with Badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.network(
                  '${ApiConstants.imgBaseUrl}$banner',
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(height: 140, color: Colors.grey),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                  child: const Text('UPCOMING', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
          
          Padding(
            padding: const EdgeInsets.all(12.0), // Reduced from 15
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(id, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12), // Reduced from 15
                
                // Info Grid (2x2)
                _buildInfoGrid(t),
                
                const SizedBox(height: 12), // Reduced from 15
                
                // Prize Bar
                Row(
                  children: [
                    _buildPrizeChip('ENTRY', '₹${t['entryFee'] ?? 0}', AppColors.primary),
                    const SizedBox(width: 8),
                    _buildPrizeChip('WIN', '₹${t['winningFee'] ?? 0}', Colors.amber),
                  ],
                ),
                
                const SizedBox(height: 12), // Reduced from 15
                
                ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TournamentDetailsScreen(tournament: t)),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('JOIN NOW', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(Map<String, dynamic> t) {
    return Column(
      children: [
        Row(
          children: [
            _buildMiniInfo(Icons.gamepad, 'MODE', t['mode']?.toString().toUpperCase() ?? 'N/A'),
            _buildMiniInfo(Icons.map, 'MAP', t['map']?.toString().toUpperCase() ?? 'BERMUDA'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildMiniInfo(Icons.groups, 'SLOTS', '${(t['maxSlots'] ?? 0) - (t['registeredPlayers'] ?? 0)} AVAILABLE'),
            _buildMiniInfo(Icons.calendar_month, 'START', _formatDate(t['startTime'])),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniInfo(IconData icon, String label, String value) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 8, color: Colors.grey, fontWeight: FontWeight.bold)),
                Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrizeChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(fontSize: 9, color: color, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

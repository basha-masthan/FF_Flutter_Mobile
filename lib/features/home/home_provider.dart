import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/api_constants.dart';

class HomeProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = false;
  List<dynamic> _banners = [];
  List<dynamic> _tournaments = [];
  Map<String, dynamic>? _stats;

  bool get isLoading => _isLoading;
  List<dynamic> get banners => _banners;
  List<dynamic> get tournaments => _tournaments;
  Map<String, dynamic>? get stats => _stats;

  Future<void> fetchData() async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    // Fetch each piece of data independently to prevent one failure from blocking others
    await Future.wait([
      _fetchBanners(),
      _fetchTournaments(),
      _fetchStats(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchBanners() async {
    try {
      final data = await _apiClient.get(ApiConstants.banners);
      _banners = data ?? [];
    } catch (e) {
      debugPrint('HomeProvider: Banners fetch failed: $e');
      _banners = [];
    }
  }

  Future<void> _fetchTournaments() async {
    try {
      final data = await _apiClient.get(ApiConstants.tournaments);
      if (data is List) {
        _tournaments = data;
      } else {
        debugPrint('HomeProvider: Tournaments data is not a list: $data');
        _tournaments = [];
      }
    } catch (e) {
      debugPrint('HomeProvider: Tournaments fetch failed: $e');
      _tournaments = [];
    }
  }

  Future<void> _fetchStats() async {
    try {
      final data = await _apiClient.get(ApiConstants.stats);
      if (data is Map<String, dynamic>) {
        _stats = data;
      }
    } catch (e) {
      debugPrint('HomeProvider: Stats fetch failed: $e');
      _stats = null;
    }
  }
}

import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/api_constants.dart';

class ProfileProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = false;
  Map<String, dynamic>? _profile;
  List<dynamic> _transactions = [];
  List<dynamic> _myTournaments = [];

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get profile => _profile;
  List<dynamic> get transactions => _transactions;
  List<dynamic> get myTournaments => _myTournaments;

  Future<void> fetchProfile() async {
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    // Fetch profile, transactions, and tournaments independently
    await Future.wait([
      _fetchUserData(),
      _fetchTransactions(),
      _fetchMyTournaments(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchUserData() async {
    try {
      final data = await _apiClient.get(ApiConstants.profile);
      // Some APIs wrap the profile in a 'user' or 'data' key
      if (data is Map<String, dynamic>) {
        if (data.containsKey('user')) {
          _profile = data['user'];
        } else if (data.containsKey('data')) {
          _profile = data['data'];
        } else {
          _profile = data;
        }
      }
    } catch (e) {
      debugPrint('ProfileProvider: Profile fetch failed: $e');
    }
  }

  Future<void> _fetchTransactions() async {
    try {
      final data = await _apiClient.get(ApiConstants.transactions);
      if (data is List) {
        _transactions = data;
      } else if (data is Map && data.containsKey('transactions')) {
        _transactions = data['transactions'];
      } else {
        _transactions = [];
      }
    } catch (e) {
      debugPrint('ProfileProvider: Transactions fetch failed: $e');
      _transactions = [];
    }
  }

  Future<void> _fetchMyTournaments() async {
    try {
      final data = await _apiClient.get(ApiConstants.myTournaments);
       if (data is List) {
        _myTournaments = data;
      } else if (data is Map && data.containsKey('tournaments')) {
        _myTournaments = data['tournaments'];
      } else {
        _myTournaments = [];
      }
    } catch (e) {
      debugPrint('ProfileProvider: My Tournaments fetch failed: $e');
      _myTournaments = [];
    }
  }

  Future<bool> withdraw(double amount, String upiId) async {
    try {
      await _apiClient.post(ApiConstants.withdraw, body: {
        'amount': amount,
        'upiId': upiId,
      });
      await fetchProfile(); // Refresh balance
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // --- Payment / Deposit Logic ---

  Future<Map<String, dynamic>> createOrder(double amount) async {
    try {
      final response = await _apiClient.post(ApiConstants.createPaymentOrder, body: {
        'amount': amount,
      });
      return response as Map<String, dynamic>;
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> verifyPayment(Map<String, dynamic> paymentData) async {
    try {
      await _apiClient.post(ApiConstants.verifyPayment, body: paymentData);
      await fetchProfile(); // Refresh balance after success
      return true;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getRazorpayKey() async {
    try {
      final response = await _apiClient.get(ApiConstants.getRazorpayKey);
      if (response is Map) {
        return (response['key'] ?? response['razorpayKey'] ?? '').toString();
      }
      return '';
    } catch (e) {
      return '';
    }
  }
}

import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/constants/api_constants.dart';

class TournamentProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = false;
  Map<String, dynamic>? _registration;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get registration => _registration;

  Future<void> checkRegistration(String tournamentId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _registration = await _apiClient.get(ApiConstants.userRegistration(tournamentId));
    } catch (e) {
      _registration = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String tournamentId, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiClient.post(ApiConstants.tournamentRegister(tournamentId), body: data);
      await checkRegistration(tournamentId);
      return true;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

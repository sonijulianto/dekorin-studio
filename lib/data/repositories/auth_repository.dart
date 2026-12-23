import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_user.dart';
import '../services/api_client.dart';

/// Repository handling authentication, session persistence, and credit history.
class AuthRepository {
  AuthRepository({required this.apiClient});

  static const String _tokenKey = 'dekorin_access_token';
  final ApiClient apiClient;

  Future<AppUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);
    if (savedToken == null || savedToken.isEmpty) return null;

    apiClient.setAccessToken(savedToken);
    try {
      final data = await apiClient.getJson('/api/v1/auth/me');
      final userJson = data['user'] as Map<String, dynamic>?;
      if (userJson == null) return null;
      return AppUser.fromJson(userJson);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await logout();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final data = await apiClient.postJson('/api/v1/auth/register', {
      'email': email,
      'password': password,
      'display_name': displayName,
    });
    return _persistAuthResponse(data);
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final data = await apiClient.postJson('/api/v1/auth/login', {
      'email': email,
      'password': password,
    });
    return _persistAuthResponse(data);
  }

  Future<({int balance, List<CreditTransaction> transactions})>
  fetchCreditHistory() async {
    final data = await apiClient.getJson('/api/v1/credits/history');
    final balance = (data['credit_balance'] as num?)?.toInt() ?? 0;
    final rawList = data['transactions'] as List<dynamic>? ?? const [];
    final transactions = rawList
        .whereType<Map<String, dynamic>>()
        .map(CreditTransaction.fromJson)
        .toList();
    return (balance: balance, transactions: transactions);
  }

  Future<void> logout() async {
    apiClient.setAccessToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<AppUser> _persistAuthResponse(Map<String, dynamic> data) async {
    final token = data['access_token'] as String? ?? '';
    final userJson = data['user'] as Map<String, dynamic>? ?? const {};

    apiClient.setAccessToken(token);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);

    return AppUser.fromJson(userJson);
  }
}

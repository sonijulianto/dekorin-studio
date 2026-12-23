import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/services/api_client.dart';
import '../../../../domain/models/app_user.dart';

/// ViewModel managing user authentication state, Dekorin Credit balance, and ledger history.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this._authRepository});

  final AuthRepository _authRepository;

  AppUser? _user;
  AppUser? get user => _user;

  bool get isLoggedIn => _user != null;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<CreditTransaction> _transactions = const [];
  List<CreditTransaction> get transactions => _transactions;

  Future<void> restoreSession() async {
    final restored = await _authRepository.restoreSession();
    if (restored != null) {
      _user = restored;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setBusy(true);
    try {
      _user = await _authRepository.login(email: email, password: password);
      _errorMessage = null;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Tidak dapat terhubung ke server. Pastikan API Golang sedang berjalan.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setBusy(true);
    try {
      _user = await _authRepository.register(
        email: email,
        password: password,
        displayName: displayName,
      );
      _errorMessage = null;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage =
          'Tidak dapat terhubung ke server. Pastikan API Golang sedang berjalan.';
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> loadCreditHistory() async {
    if (!isLoggedIn) return;
    try {
      final result = await _authRepository.fetchCreditHistory();
      _transactions = result.transactions;
      _user = _user?.copyWith(creditBalance: result.balance);
      notifyListeners();
    } catch (_) {
      // Keep cached user balance when offline.
    }
  }

  void updateCreditBalance(int newBalance) {
    if (_user == null) return;
    _user = _user!.copyWith(creditBalance: newBalance);
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _user = null;
    _transactions = const [];
    _errorMessage = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}

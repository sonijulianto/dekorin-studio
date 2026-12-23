/// Authenticated Dekorin Studio user profile and credit balance.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.creditBalance,
    this.avatarUrl = '',
    this.authProvider = 'email',
    this.role = 'user',
  });

  final String id;
  final String email;
  final String displayName;
  final String avatarUrl;
  final String authProvider;
  final int creditBalance;
  final String role;

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String? ?? '',
      authProvider: json['auth_provider'] as String? ?? 'email',
      creditBalance: (json['credit_balance'] as num?)?.toInt() ?? 0,
      role: json['role'] as String? ?? 'user',
    );
  }

  AppUser copyWith({int? creditBalance, String? displayName}) {
    return AppUser(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl,
      authProvider: authProvider,
      creditBalance: creditBalance ?? this.creditBalance,
      role: role,
    );
  }
}

/// Immutable ledger entry for Dekorin Credit mutations.
class CreditTransaction {
  const CreditTransaction({
    required this.id,
    required this.amount,
    required this.txType,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final int amount;
  final String txType;
  final String note;
  final DateTime createdAt;

  bool get isIncome => amount >= 0;

  factory CreditTransaction.fromJson(Map<String, dynamic> json) {
    return CreditTransaction(
      id: json['id'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      txType: json['tx_type'] as String? ?? '',
      note: json['note'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

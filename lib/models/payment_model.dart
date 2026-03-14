/// Payment Model - Represents a payment method
class PaymentMethodModel {
  final String id;
  final String type; // upi, card, wallet, cash, netbanking
  final String name;
  final String? detail; // last 4 digits or UPI ID
  final String? icon;
  final bool isDefault;
  final bool isActive;
  final DateTime? addedAt;

  PaymentMethodModel({
    required this.id,
    required this.type,
    required this.name,
    this.detail,
    this.icon,
    this.isDefault = false,
    this.isActive = true,
    this.addedAt,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      name: json['name'] ?? '',
      detail: json['detail'],
      icon: json['icon'],
      isDefault: json['is_default'] ?? false,
      isActive: json['is_active'] ?? true,
      addedAt: json['added_at'] != null
          ? DateTime.parse(json['added_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'detail': detail,
      'icon': icon,
      'is_default': isDefault,
      'is_active': isActive,
      'added_at': addedAt?.toIso8601String(),
    };
  }

  PaymentMethodModel copyWith({
    String? id,
    String? type,
    String? name,
    String? detail,
    String? icon,
    bool? isDefault,
    bool? isActive,
    DateTime? addedAt,
  }) {
    return PaymentMethodModel(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      detail: detail ?? this.detail,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      isActive: isActive ?? this.isActive,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  /// Get display subtitle
  String get subtitle {
    if (detail != null && detail!.isNotEmpty) {
      return detail!;
    }
    return type.toUpperCase();
  }

  /// Get default payment methods
  static List<PaymentMethodModel> getDefaultMethods() {
    return [
      PaymentMethodModel(
        id: 'cash',
        type: 'cash',
        name: 'Cash',
        detail: 'Pay in cash',
        isDefault: true,
      ),
      PaymentMethodModel(
        id: 'gpay',
        type: 'upi',
        name: 'Google Pay',
        detail: 'user@oksbi',
      ),
      PaymentMethodModel(
        id: 'phonepe',
        type: 'upi',
        name: 'PhonePe',
        detail: 'user@ybl',
      ),
      PaymentMethodModel(
        id: 'paytm',
        type: 'wallet',
        name: 'Paytm Wallet',
        detail: '₹250 balance',
      ),
    ];
  }

  @override
  String toString() => 'PaymentMethodModel(id: $id, name: $name, type: $type)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentMethodModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Transaction Model - Represents a wallet transaction
class TransactionModel {
  final String id;
  final String type; // credit, debit
  final double amount;
  final String title;
  final String? subtitle;
  final String? tripId;
  final DateTime createdAt;
  final String status; // pending, completed, failed, refunded

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.title,
    this.subtitle,
    this.tripId,
    required this.createdAt,
    this.status = 'completed',
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] ?? '',
      type: json['type'] ?? 'debit',
      amount: (json['amount'] ?? 0).toDouble(),
      title: json['title'] ?? '',
      subtitle: json['subtitle'],
      tripId: json['trip_id'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      status: json['status'] ?? 'completed',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'title': title,
      'subtitle': subtitle,
      'trip_id': tripId,
      'created_at': createdAt.toIso8601String(),
      'status': status,
    };
  }

  /// Check if credit
  bool get isCredit => type == 'credit';

  /// Get formatted amount with sign
  String get formattedAmount {
    final sign = isCredit ? '+' : '-';
    return '$sign₹${amount.toStringAsFixed(0)}';
  }

  /// Get sample transactions for demo
  static List<TransactionModel> getSampleTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(
        id: 'txn_001',
        type: 'debit',
        amount: 120,
        title: 'Trip Payment',
        subtitle: 'Trip #123',
        createdAt: now,
      ),
      TransactionModel(
        id: 'txn_002',
        type: 'credit',
        amount: 500,
        title: 'Money Added',
        subtitle: 'Via Google Pay',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      TransactionModel(
        id: 'txn_003',
        type: 'debit',
        amount: 180,
        title: 'Trip Payment',
        subtitle: 'Trip #122',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      TransactionModel(
        id: 'txn_004',
        type: 'credit',
        amount: 50,
        title: 'Cashback',
        subtitle: 'Promo applied',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  @override
  String toString() => 'TransactionModel(id: $id, type: $type, amount: $amount)';
}

/// Wallet Model - User's wallet
class WalletModel {
  final double balance;
  final List<TransactionModel> transactions;
  final bool isActive;

  WalletModel({
    this.balance = 0,
    this.transactions = const [],
    this.isActive = true,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: (json['balance'] ?? 0).toDouble(),
      transactions: (json['transactions'] as List?)
          ?.map((t) => TransactionModel.fromJson(t))
          .toList() ?? [],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'transactions': transactions.map((t) => t.toJson()).toList(),
      'is_active': isActive,
    };
  }

  String get formattedBalance => '₹${balance.toStringAsFixed(0)}';

  /// Create sample wallet for demo
  factory WalletModel.sample() {
    return WalletModel(
      balance: 250,
      transactions: TransactionModel.getSampleTransactions(),
    );
  }
}


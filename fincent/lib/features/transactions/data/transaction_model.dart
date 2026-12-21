/// Data model for a category stored in SQLite.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.colorHex,
    required this.iconName,
  });

  final int id;
  final String name;
  final String type;
  final String colorHex;
  final String iconName;

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: map['name'] as String? ?? 'Uncategorized',
      type: map['type'] as String? ?? 'expense',
      colorHex: map['color_hex'] as String? ?? '#64748B',
      iconName: map['icon_name'] as String? ?? 'receipt',
    );
  }
}

/// Data model for a financial transaction (`expense`, `income`, or `transfer`).
class TransactionModel {
  const TransactionModel({
    this.id,
    required this.type,
    required this.amount,
    required this.walletId,
    this.toWalletId,
    this.categoryId,
    this.note,
    required this.date,
    required this.createdAt,
    this.walletName,
    this.toWalletName,
    this.categoryName,
  });

  final int? id;
  final String type;
  final int amount;
  final int walletId;
  final int? toWalletId;
  final int? categoryId;
  final String? note;
  final String date;
  final String createdAt;

  // Joined display metadata (not written back to SQLite).
  final String? walletName;
  final String? toWalletName;
  final String? categoryName;

  String get displayTitle {
    final trimmed = note?.trim() ?? '';
    if (trimmed.isNotEmpty) return trimmed;
    if (type == 'transfer') {
      final to = toWalletName ?? 'Wallet';
      return 'Transfer to $to';
    }
    return categoryName ?? 'Uncategorized';
  }

  String get timeLabel {
    final parsed = DateTime.tryParse(createdAt);
    if (parsed == null) return '';
    final hh = parsed.hour.toString().padLeft(2, '0');
    final mm = parsed.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String get displaySubtitle {
    if (type == 'transfer') {
      final from = walletName ?? 'Wallet';
      final to = toWalletName ?? 'Wallet';
      return [
        '$from → $to',
        if (timeLabel.isNotEmpty) timeLabel,
      ].join(' • ');
    }
    return [
      walletName ?? 'Wallet',
      if (timeLabel.isNotEmpty) timeLabel,
    ].join(' • ');
  }

  DateTime get parsedDate => DateTime.tryParse(date) ?? DateTime.now();

  Map<String, Object?> toDbMap() => {
    if (id != null) 'id': id,
    'type': type,
    'amount': amount,
    'wallet_id': walletId,
    'to_wallet_id': toWalletId,
    'category_id': categoryId,
    'note': note?.trim(),
    'date': date,
    'created_at': createdAt,
  };

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    return TransactionModel(
      id: (map['id'] as num?)?.toInt(),
      type: map['type'] as String? ?? 'expense',
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      walletId: (map['wallet_id'] as num?)?.toInt() ?? 0,
      toWalletId: (map['to_wallet_id'] as num?)?.toInt(),
      categoryId: (map['category_id'] as num?)?.toInt(),
      note: map['note'] as String?,
      date: map['date'] as String? ?? '',
      createdAt: map['created_at'] as String? ?? '',
      walletName: map['wallet_name'] as String?,
      toWalletName: map['to_wallet_name'] as String?,
      categoryName: map['category_name'] as String?,
    );
  }
}

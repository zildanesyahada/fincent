/// Domain/data model for a Fincent wallet stored in SQLite.
class WalletModel {
  const WalletModel({
    this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.colorHex = '#4F46E5',
    this.iconName = 'shield',
    this.isGoal = false,
    this.isArchived = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String type;
  final int balance;
  final String colorHex;
  final String iconName;
  final bool isGoal;
  final bool isArchived;
  final String createdAt;

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'type': type,
    'balance': balance,
    'color_hex': colorHex,
    'icon_name': iconName,
    'is_goal': isGoal ? 1 : 0,
    'is_archived': isArchived ? 1 : 0,
    'created_at': createdAt,
  };

  factory WalletModel.fromMap(Map<String, Object?> map) {
    return WalletModel(
      id: map['id'] as int?,
      name: map['name'] as String? ?? 'Wallet',
      type: map['type'] as String? ?? 'Cash',
      balance: (map['balance'] as num?)?.toInt() ?? 0,
      colorHex: map['color_hex'] as String? ?? '#4F46E5',
      iconName: map['icon_name'] as String? ?? 'shield',
      isGoal: (map['is_goal'] as num?)?.toInt() == 1,
      isArchived: (map['is_archived'] as num?)?.toInt() == 1,
      createdAt: map['created_at'] as String? ?? '',
    );
  }
}

class Account {
  final int id;
  final String name;
  final String type;
  final double balance;
  final bool includeInTotal;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.includeInTotal,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: json['id'] as int,
        name: json['name'] as String,
        type: json['type'] as String,
        balance: (json['balance'] as num).toDouble(),
        includeInTotal: json['include_in_total'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type,
        'balance': balance,
        'include_in_total': includeInTotal,
      };

  Account copyWith({
    int? id,
    String? name,
    String? type,
    double? balance,
    bool? includeInTotal,
  }) =>
      Account(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        balance: balance ?? this.balance,
        includeInTotal: includeInTotal ?? this.includeInTotal,
      );

  static String typeLabel(String type) {
    switch (type) {
      case 'checking':
        return 'Conta corrente';
      case 'savings':
        return 'Poupança';
      case 'cash':
        return 'Dinheiro';
      case 'investment':
        return 'Investimentos';
      default:
        return type;
    }
  }
}

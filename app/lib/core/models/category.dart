class Category {
  final int id;
  final String name;
  final String icon;
  final String color;
  final bool isDefault;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as int,
        name: json['name'] as String,
        icon: json['icon'] as String? ?? '',
        color: json['color'] as String? ?? '#BDC3C7',
        isDefault: json['is_default'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'icon': icon,
        'color': color,
      };
}

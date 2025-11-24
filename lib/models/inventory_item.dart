class InventoryItem {
  String id;
  String name;
  int quantity;
  double reorderLevel;
  String category;
  DateTime lastUpdated;

  InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.reorderLevel,
    required this.category,
    required this.lastUpdated,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'reorderLevel': reorderLevel,
    'category': category,
    'lastUpdated': lastUpdated.toIso8601String(),
  };

  factory InventoryItem.fromJson(Map<String, dynamic> json) => InventoryItem(
    id: json['id'],
    name: json['name'],
    quantity: json['quantity'],
    reorderLevel: json['reorderLevel'],
    category: json['category'],
    lastUpdated: DateTime.parse(json['lastUpdated']),
  );
}

import 'category.dart';

class ShoppingItem {
  final int? id;
  final int listId;
  final String name;
  final int quantity;
  final bool isCompleted;
  final bool isFavorite;
  final String categoryId;
  final int orderIndex;
  final DateTime createdAt;

  ShoppingItem({
    this.id,
    required this.listId,
    required this.name,
    this.quantity = 1,
    this.isCompleted = false,
    this.isFavorite = false,
    required this.categoryId,
    this.orderIndex = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listId': listId,
      'name': name,
      'quantity': quantity,
      'isCompleted': isCompleted ? 1 : 0,
      'isFavorite': isFavorite ? 1 : 0,
      'categoryId': categoryId,
      'orderIndex': orderIndex,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      id: map['id'] as int?,
      listId: map['listId'] as int,
      name: map['name'] as String,
      quantity: map['quantity'] as int,
      isCompleted: (map['isCompleted'] as int) == 1,
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      categoryId: map['categoryId'] as String? ?? Categories.INNE.id,
      orderIndex: map['orderIndex'] as int? ?? 0,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  ShoppingItem copyWith({
    int? id,
    int? listId,
    String? name,
    int? quantity,
    bool? isCompleted,
    bool? isFavorite,
    String? categoryId,
    int? orderIndex,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavorite: isFavorite ?? this.isFavorite,
      categoryId: categoryId ?? this.categoryId,
      orderIndex: orderIndex ?? this.orderIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

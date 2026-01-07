import 'category.dart';

class ShoppingItem {
  final int? id;
  final int listId;
  final String name;
  final int quantity;
  final bool isCompleted;
  final String categoryId;
  final DateTime createdAt;

  ShoppingItem({
    this.id,
    required this.listId,
    required this.name,
    this.quantity = 1,
    this.isCompleted = false,
    required this.categoryId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'listId': listId,
      'name': name,
      'quantity': quantity,
      'isCompleted': isCompleted ? 1 : 0,
      'categoryId': categoryId,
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
      categoryId: map['categoryId'] as String? ?? Categories.INNE.id,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  ShoppingItem copyWith({
    int? id,
    int? listId,
    String? name,
    int? quantity,
    bool? isCompleted,
    String? categoryId,
    DateTime? createdAt,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      listId: listId ?? this.listId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      isCompleted: isCompleted ?? this.isCompleted,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

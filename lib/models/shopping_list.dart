import 'shopping_item.dart';

class ShoppingList {
  final int? id;
  final String name;
  final DateTime createdAt;
  final DateTime? scheduledDate;
  final List<ShoppingItem> items;

  ShoppingList({
    this.id,
    required this.name,
    DateTime? createdAt,
    this.scheduledDate,
    List<ShoppingItem>? items,
  })  : createdAt = createdAt ?? DateTime.now(),
        items = items ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'scheduledDate': scheduledDate?.millisecondsSinceEpoch,
    };
  }

  factory ShoppingList.fromMap(Map<String, dynamic> map) {
    return ShoppingList(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      scheduledDate: map['scheduledDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['scheduledDate'] as int)
          : null,
    );
  }

  ShoppingList copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    DateTime? scheduledDate,
    List<ShoppingItem>? items,
  }) {
    return ShoppingList(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      items: items ?? this.items,
    );
  }

  bool get isScheduled => scheduledDate != null && scheduledDate!.isAfter(DateTime.now());
  bool get isPastScheduled => scheduledDate != null && scheduledDate!.isBefore(DateTime.now());

  int get activeItemCount => items.where((item) => !item.isCompleted).length;
  int get totalItemCount => items.length;
  bool get isCompleted => items.isNotEmpty && items.every((item) => item.isCompleted);
}

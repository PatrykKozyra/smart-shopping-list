import 'package:flutter/foundation.dart';
import '../models/shopping_item.dart';
import '../services/database_service.dart';

class ShoppingProvider with ChangeNotifier {
  List<ShoppingItem> _items = [];
  int? _currentListId;
  bool _isLoading = true;

  List<ShoppingItem> get items => _items;
  int? get currentListId => _currentListId;
  bool get isLoading => _isLoading;

  List<ShoppingItem> get activeItems =>
      _items.where((item) => !item.isCompleted).toList();

  List<ShoppingItem> get completedItems =>
      _items.where((item) => item.isCompleted).toList();

  void setCurrentListId(int? listId) {
    _currentListId = listId;
    if (listId != null) {
      loadItems(listId);
    } else {
      _items = [];
      notifyListeners();
    }
  }

  Future<void> loadItems(int listId) async {
    _isLoading = true;
    _currentListId = listId;
    notifyListeners();

    try {
      _items = await DatabaseService.instance.getItemsByListId(listId);
    } catch (e) {
      debugPrint('Error loading items: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addItem(String name, int quantity, String categoryId) async {
    if (_currentListId == null) {
      debugPrint('Error: No list selected');
      return;
    }
    final item = ShoppingItem(
      listId: _currentListId!,
      name: name,
      quantity: quantity,
      categoryId: categoryId,
    );
    final id = await DatabaseService.instance.insertItem(item);
    _items.insert(0, item.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateItem(ShoppingItem item) async {
    await DatabaseService.instance.updateItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }

  Future<void> toggleComplete(ShoppingItem item) async {
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    await updateItem(updated);
  }

  Future<void> deleteItem(int id) async {
    await DatabaseService.instance.deleteItem(id);
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> updateQuantity(ShoppingItem item, int quantity) async {
    if (quantity > 0) {
      final updated = item.copyWith(quantity: quantity);
      await updateItem(updated);
    }
  }
}

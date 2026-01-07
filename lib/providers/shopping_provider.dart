import 'package:flutter/foundation.dart';
import '../models/shopping_item.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';

class ShoppingProvider with ChangeNotifier {
  List<ShoppingItem> _items = [];
  int? _currentListId;
  bool _isLoading = true;
  ShoppingItem? _lastToggledItem;
  bool _lastToggleState = false;

  List<ShoppingItem> get items => _items;
  int? get currentListId => _currentListId;
  bool get isLoading => _isLoading;
  ShoppingItem? get lastToggledItem => _lastToggledItem;
  bool get canUndo => _lastToggledItem != null;

  List<ShoppingItem> get activeItems =>
      _items.where((item) => !item.isCompleted).toList();

  List<ShoppingItem> get completedItems =>
      _items.where((item) => item.isCompleted).toList();

  bool get autoMoveCheckedItems {
    return PreferencesService.instance.getAutoMoveCheckedItems() ?? true;
  }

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
      _sortItems();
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
    
    // Get max orderIndex for this category in this list
    final categoryItems = _items.where((i) => 
      i.categoryId == categoryId && !i.isCompleted
    ).toList();
    int maxOrder = 0;
    if (categoryItems.isNotEmpty) {
      maxOrder = categoryItems.map((i) => i.orderIndex).reduce((a, b) => a > b ? a : b);
    }
    
    final item = ShoppingItem(
      listId: _currentListId!,
      name: name,
      quantity: quantity,
      categoryId: categoryId,
      orderIndex: maxOrder + 1,
    );
    final id = await DatabaseService.instance.insertItem(item);
    _items.add(item.copyWith(id: id));
    _sortItems();
    notifyListeners();
  }

  void _sortItems() {
    _items.sort((a, b) {
      // First by category
      final categoryCompare = a.categoryId.compareTo(b.categoryId);
      if (categoryCompare != 0) return categoryCompare;
      
      // Then by checked state (if auto-move enabled)
      if (autoMoveCheckedItems) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1; // Unchecked first
        }
      }
      
      // Then by orderIndex
      final orderCompare = a.orderIndex.compareTo(b.orderIndex);
      if (orderCompare != 0) return orderCompare;
      
      // Finally by createdAt
      return a.createdAt.compareTo(b.createdAt);
    });
  }

  Future<void> updateItem(ShoppingItem item) async {
    await DatabaseService.instance.updateItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
      notifyListeners();
    }
  }

  Future<void> toggleComplete(ShoppingItem item, {bool showUndo = true}) async {
    // Store previous state for undo
    if (showUndo) {
      _lastToggledItem = item;
      _lastToggleState = item.isCompleted;
    }
    
    final updated = item.copyWith(isCompleted: !item.isCompleted);
    
    // If auto-move enabled and item is being checked, move to bottom of category
    if (autoMoveCheckedItems && updated.isCompleted) {
      final categoryItems = _items.where((i) => 
        i.categoryId == item.categoryId && i.id != item.id
      ).toList();
      int maxOrder = 0;
      if (categoryItems.isNotEmpty) {
        maxOrder = categoryItems.map((i) => i.orderIndex).reduce((a, b) => a > b ? a : b);
      }
      final movedItem = updated.copyWith(orderIndex: maxOrder + 1);
      await updateItem(movedItem);
      _sortItems();
    } else {
      await updateItem(updated);
      _sortItems();
    }
    
    notifyListeners();
  }

  Future<void> undoLastToggle() async {
    if (_lastToggledItem == null) return;
    
    final item = _items.firstWhere(
      (i) => i.id == _lastToggledItem!.id,
      orElse: () => _lastToggledItem!,
    );
    
    final reverted = item.copyWith(isCompleted: _lastToggleState);
    await updateItem(reverted);
    _sortItems();
    
    _lastToggledItem = null;
    notifyListeners();
  }

  Future<void> reorderItems(List<ShoppingItem> reorderedItems, String categoryId) async {
    // Update orderIndex for all items in the reordered list
    final itemsToUpdate = <ShoppingItem>[];
    
    for (int i = 0; i < reorderedItems.length; i++) {
      final item = reorderedItems[i];
      final updated = item.copyWith(orderIndex: i);
      final index = _items.indexWhere((it) => it.id == item.id);
      if (index != -1) {
        _items[index] = updated;
        itemsToUpdate.add(updated);
      }
    }
    
    if (itemsToUpdate.isNotEmpty) {
      await DatabaseService.instance.updateItemsOrder(itemsToUpdate);
    }
    
    _sortItems();
    notifyListeners();
  }

  Future<void> reorderItemsCrossCategory(List<ShoppingItem> itemsToUpdate) async {
    // Update items in the provider
    for (var updatedItem in itemsToUpdate) {
      final index = _items.indexWhere((it) => it.id == updatedItem.id);
      if (index != -1) {
        _items[index] = updatedItem;
      }
    }
    
    // Update in database
    await DatabaseService.instance.updateItemsOrder(itemsToUpdate);
    
    // Also update categoryId if changed
    for (var item in itemsToUpdate) {
      await DatabaseService.instance.updateItem(item);
    }
    
    _sortItems();
    notifyListeners();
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

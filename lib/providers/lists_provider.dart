import 'package:flutter/foundation.dart';
import '../models/shopping_list.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class ListsProvider with ChangeNotifier {
  List<ShoppingList> _lists = [];
  ShoppingList? _currentList;
  bool _isLoading = true;

  List<ShoppingList> get lists => _lists;
  ShoppingList? get currentList => _currentList;
  bool get isLoading => _isLoading;

  Future<void> loadLists() async {
    _isLoading = true;
    notifyListeners();

    try {
      _lists = await DatabaseService.instance.getAllListsWithItems();
      // If no current list is selected, select the first one (or most recent)
      if (_currentList == null && _lists.isNotEmpty) {
        _currentList = _lists.first;
      }
    } catch (e) {
      debugPrint('Error loading lists: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createList(String name, {DateTime? scheduledDate}) async {
    final list = ShoppingList(name: name, scheduledDate: scheduledDate);
    final id = await DatabaseService.instance.insertList(list);
    final newList = list.copyWith(id: id);
    _lists.insert(0, newList);
    _currentList = newList;
    notifyListeners();
  }

  Future<void> updateList(ShoppingList list) async {
    await DatabaseService.instance.updateList(list);
    final index = _lists.indexWhere((l) => l.id == list.id);
    if (index != -1) {
      _lists[index] = list;
      if (_currentList?.id == list.id) {
        _currentList = list;
      }
      notifyListeners();
    }
  }

  Future<void> deleteList(int id) async {
    // Cancel notification if scheduled
    await NotificationService.instance.cancelNotification(id);
    
    await DatabaseService.instance.deleteList(id);
    _lists.removeWhere((list) => list.id == id);
    if (_currentList?.id == id) {
      _currentList = _lists.isNotEmpty ? _lists.first : null;
    }
    notifyListeners();
  }

  void selectList(ShoppingList? list) {
    _currentList = list;
    notifyListeners();
  }

  Future<void> refreshCurrentList() async {
    if (_currentList?.id != null) {
      final refreshed = await DatabaseService.instance.getListWithItems(_currentList!.id!);
      final index = _lists.indexWhere((l) => l.id == refreshed.id);
      if (index != -1) {
        _lists[index] = refreshed;
      }
      _currentList = refreshed;
      notifyListeners();
    }
  }

  String _generateDuplicateName(String originalName) {
    // Check if name already ends with (Copy) or (Copy N)
    final copyPattern = RegExp(r'^(.+?)\s*\(Copy(?:\s+(\d+))?\)$');
    final match = copyPattern.firstMatch(originalName);
    
    if (match != null) {
      final baseName = match.group(1)!.trim();
      final copyNumber = match.group(2);
      
      if (copyNumber != null) {
        // Increment the copy number
        final newNumber = int.parse(copyNumber) + 1;
        return '$baseName (Copy $newNumber)';
      } else {
        // First copy, add number 2
        return '$baseName (Copy 2)';
      }
    } else {
      // No copy suffix, add (Copy)
      return '$originalName (Copy)';
    }
  }

  String _getUniqueDuplicateName(String baseName) {
    String candidateName = _generateDuplicateName(baseName);
    
    // Check if name already exists, if so, increment
    int counter = 2;
    while (_lists.any((list) => list.name == candidateName)) {
      final copyPattern = RegExp(r'^(.+?)\s*\(Copy(?:\s+(\d+))?\)$');
      final match = copyPattern.firstMatch(baseName);
      
      if (match != null) {
        final originalBase = match.group(1)!.trim();
        candidateName = '$originalBase (Copy $counter)';
      } else {
        candidateName = '$baseName (Copy $counter)';
      }
      counter++;
    }
    
    return candidateName;
  }

  Future<ShoppingList> duplicateList(int listId) async {
    final sourceList = _lists.firstWhere((l) => l.id == listId);
    final newListName = _getUniqueDuplicateName(sourceList.name);
    
    final newListId = await DatabaseService.instance.duplicateList(listId, newListName);
    
    // Reload lists to get the new duplicated list
    await loadLists();
    
    // Select the newly duplicated list
    final duplicatedList = _lists.firstWhere((l) => l.id == newListId);
    _currentList = duplicatedList;
    notifyListeners();
    
    return duplicatedList;
  }
}

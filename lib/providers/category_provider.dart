import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/database_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      final categoryMaps = await DatabaseService.instance.getAllCategories();
      _categories = categoryMaps.map((map) {
        return Category(
          id: map['id'] as String,
          name: map['name'] as String,
        );
      }).toList();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  bool isPredefined(String categoryId) {
    // Check if it's a predefined category ID
    return Categories.isPredefined(categoryId);
  }

  Future<String> addCategory(String name) async {
    if (name.trim().isEmpty) {
      throw Exception('Category name cannot be empty');
    }

    // Check if category with same name already exists
    if (_categories.any((c) => c.name.trim().toLowerCase() == name.trim().toLowerCase())) {
      throw Exception('Category with this name already exists');
    }

    final id = await DatabaseService.instance.insertCategory(name.trim());
    await loadCategories();
    return id;
  }

  Future<void> updateCategory(String id, String name) async {
    if (name.trim().isEmpty) {
      throw Exception('Category name cannot be empty');
    }

    // Check if it's predefined
    if (isPredefined(id)) {
      throw Exception('Cannot edit predefined category');
    }

    // Check if another category with same name exists
    if (_categories.any((c) => c.id != id && c.name.trim().toLowerCase() == name.trim().toLowerCase())) {
      throw Exception('Category with this name already exists');
    }

    await DatabaseService.instance.updateCategory(id, name.trim());
    await loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    // Check if it's predefined
    if (isPredefined(id)) {
      throw Exception('Cannot delete predefined category');
    }

    await DatabaseService.instance.deleteCategory(id);
    await loadCategories();
  }

  Future<void> reorderCategories(List<Category> newOrder) async {
    final categoryIds = newOrder.map((c) => c.id).toList();
    await DatabaseService.instance.updateCategoryOrder(categoryIds);
    await loadCategories();
  }
}

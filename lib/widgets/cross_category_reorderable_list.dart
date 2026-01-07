import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import '../providers/category_provider.dart';
import 'reorderable_item_card.dart';

class CrossCategoryReorderableList extends StatefulWidget {
  final Map<String, List<ShoppingItem>> itemsByCategory;
  final Map<String, bool> categoryExpandedState;

  const CrossCategoryReorderableList({
    super.key,
    required this.itemsByCategory,
    required this.categoryExpandedState,
  });

  @override
  State<CrossCategoryReorderableList> createState() => _CrossCategoryReorderableListState();
}

class _CrossCategoryReorderableListState extends State<CrossCategoryReorderableList> {
  late Map<String, bool> _expandedState;
  ShoppingItem? _draggedItem;
  String? _dragTargetCategory;
  int? _dragTargetIndex;

  @override
  void initState() {
    super.initState();
    _expandedState = Map<String, bool>.from(widget.categoryExpandedState);
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      _expandedState[categoryId] = !(_expandedState[categoryId] ?? true);
    });
  }

  List<_ListItem> _buildFlatList() {
    final List<_ListItem> flatList = [];
    final categoryProvider = context.read<CategoryProvider>();
    if (categoryProvider.categories.isEmpty) {
      categoryProvider.loadCategories();
    }
    
    for (var category in categoryProvider.categories) {
      final items = widget.itemsByCategory[category.id] ?? [];
      if (items.isNotEmpty) {
        // Add category header
        flatList.add(_ListItem(
          type: _ListItemType.categoryHeader,
          category: category,
          itemCount: items.length,
          isExpanded: _expandedState[category.id] ?? true,
        ));
        
        // Add items if expanded
        if (_expandedState[category.id] ?? true) {
          for (var item in items) {
            flatList.add(_ListItem(
              type: _ListItemType.item,
              item: item,
              category: category,
            ));
          }
        }
      }
    }
    
    return flatList;
  }

  Future<void> _handleDrop(ShoppingItem item, String targetCategoryId, int targetIndex) async {
    final shoppingProvider = context.read<ShoppingProvider>();
    final originalCategoryId = item.categoryId;
    
    if (originalCategoryId == targetCategoryId) {
      // Same category - just reorder
      final categoryItems = List<ShoppingItem>.from(
        widget.itemsByCategory[targetCategoryId] ?? []
      );
      
      // Remove item from current position
      final currentIndex = categoryItems.indexWhere((i) => i.id == item.id);
      if (currentIndex == -1) return;
      
      categoryItems.removeAt(currentIndex);
      
      // Calculate new index
      int newIndex = targetIndex;
      if (currentIndex < targetIndex) {
        newIndex = targetIndex - 1;
      }
      if (newIndex < 0) newIndex = 0;
      if (newIndex > categoryItems.length) newIndex = categoryItems.length;
      
      // Insert at new position
      categoryItems.insert(newIndex, item);
      
      // Update orderIndex for all items
      final itemsToUpdate = <ShoppingItem>[];
      for (int i = 0; i < categoryItems.length; i++) {
        itemsToUpdate.add(categoryItems[i].copyWith(orderIndex: i));
      }
      
      await shoppingProvider.reorderItemsCrossCategory(itemsToUpdate);
    } else {
      // Different category - move item
      final targetCategoryItems = List<ShoppingItem>.from(
        widget.itemsByCategory[targetCategoryId] ?? []
      );
      
      // Remove from original category
      final originalCategoryItems = List<ShoppingItem>.from(
        widget.itemsByCategory[originalCategoryId] ?? []
      );
      originalCategoryItems.removeWhere((i) => i.id == item.id);
      
      // Insert into target category at specified index
      if (targetIndex < 0) targetIndex = 0;
      if (targetIndex > targetCategoryItems.length) targetIndex = targetCategoryItems.length;
      targetCategoryItems.insert(targetIndex, item);
      
      // Update all items
      final itemsToUpdate = <ShoppingItem>[];
      
      // Update target category items
      for (int i = 0; i < targetCategoryItems.length; i++) {
        final updated = targetCategoryItems[i].copyWith(
          categoryId: targetCategoryId,
          orderIndex: i,
        );
        itemsToUpdate.add(updated);
      }
      
      // Update original category items
      for (int i = 0; i < originalCategoryItems.length; i++) {
        itemsToUpdate.add(originalCategoryItems[i].copyWith(orderIndex: i));
      }
      
      await shoppingProvider.reorderItemsCrossCategory(itemsToUpdate);
    }
    
    context.read<ListsProvider>().refreshCurrentList();
  }

  @override
  Widget build(BuildContext context) {
    final flatList = _buildFlatList();
    final theme = Theme.of(context);
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: flatList.length,
      itemBuilder: (context, index) {
        final listItem = flatList[index];
        
        if (listItem.type == _ListItemType.categoryHeader) {
          // Category header with drag target
          return DragTarget<ShoppingItem>(
            key: ValueKey('category_${listItem.category.id}'),
            onWillAccept: (data) {
              setState(() {
                _dragTargetCategory = listItem.category.id;
                _dragTargetIndex = 0;
              });
              return true;
            },
            onLeave: (data) {
              setState(() {
                _dragTargetCategory = null;
                _dragTargetIndex = null;
              });
            },
            onAccept: (item) {
              _handleDrop(item, listItem.category.id, 0);
              setState(() {
                _dragTargetCategory = null;
                _dragTargetIndex = null;
                _draggedItem = null;
              });
            },
            builder: (context, candidateData, rejectedData) {
              final isTargeted = _dragTargetCategory == listItem.category.id;
              return Container(
                margin: const EdgeInsets.only(top: 24, bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: isTargeted
                      ? theme.colorScheme.primaryContainer.withOpacity(0.5)
                      : theme.colorScheme.primaryContainer.withOpacity(0.3),
                  border: Border(
                    left: BorderSide(
                      color: theme.colorScheme.primary,
                      width: isTargeted ? 6 : 4,
                    ),
                  ),
                ),
                child: GestureDetector(
                  onTap: () => _toggleCategory(listItem.category.id),
                  child: Row(
                    children: [
                      Icon(
                        listItem.isExpanded! ? Icons.expand_more : Icons.chevron_right,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          listItem.category.getLocalizedName(context),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimaryContainer,
                            fontSize: 16,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${listItem.itemCount}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        } else {
          // Item - draggable with drop target
          final item = listItem.item!;
          final itemIndex = _getItemIndexInCategory(item, listItem.category.id);
          
          return Column(
            children: [
              // Drop target above item (for inserting before this item)
              if (index > 0) // Don't show drop target before first item
                DragTarget<ShoppingItem>(
                  onWillAccept: (data) {
                    if (data != null && data.id != item.id) {
                      setState(() {
                        _dragTargetCategory = listItem.category.id;
                        _dragTargetIndex = itemIndex;
                      });
                      return true;
                    }
                    return false;
                  },
                  onLeave: (data) {
                    setState(() {
                      if (_dragTargetCategory == listItem.category.id && 
                          _dragTargetIndex == itemIndex) {
                        _dragTargetCategory = null;
                        _dragTargetIndex = null;
                      }
                    });
                  },
                  onAccept: (draggedItem) {
                    _handleDrop(draggedItem, listItem.category.id, itemIndex);
                    setState(() {
                      _dragTargetCategory = null;
                      _dragTargetIndex = null;
                      _draggedItem = null;
                    });
                  },
                  builder: (context, candidateData, rejectedData) {
                    final isTargeted = _dragTargetCategory == listItem.category.id && 
                                       _dragTargetIndex == itemIndex;
                    return Container(
                      height: isTargeted ? 4 : 2,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: isTargeted 
                            ? theme.colorScheme.primary 
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  },
                ),
              // Drop target below item (for inserting after this item)
              DragTarget<ShoppingItem>(
                onWillAccept: (data) {
                  if (data != null && data.id != item.id) {
                    setState(() {
                      _dragTargetCategory = listItem.category.id;
                      _dragTargetIndex = itemIndex + 1;
                    });
                    return true;
                  }
                  return false;
                },
                onLeave: (data) {
                  setState(() {
                    if (_dragTargetCategory == listItem.category.id && 
                        _dragTargetIndex == itemIndex + 1) {
                      _dragTargetCategory = null;
                      _dragTargetIndex = null;
                    }
                  });
                },
                onAccept: (draggedItem) {
                  _handleDrop(draggedItem, listItem.category.id, itemIndex + 1);
                  setState(() {
                    _dragTargetCategory = null;
                    _dragTargetIndex = null;
                    _draggedItem = null;
                  });
                },
                builder: (context, candidateData, rejectedData) {
                  final isTargeted = _dragTargetCategory == listItem.category.id && 
                                     _dragTargetIndex == itemIndex + 1;
                  return Container(
                    height: isTargeted ? 4 : 2,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isTargeted 
                          ? theme.colorScheme.primary 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                },
              ),
              // Draggable item
              LongPressDraggable<ShoppingItem>(
                key: ValueKey('item_${item.id}'),
                data: item,
                feedback: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(16),
                  color: theme.colorScheme.surface,
                  child: Container(
                    width: MediaQuery.of(context).size.width - 40,
                    padding: const EdgeInsets.all(4),
                    child: ReorderableItemCard(
                      item: item,
                      index: index,
                    ),
                  ),
                ),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ReorderableItemCard(
                      item: item,
                      index: index,
                    ),
                  ),
                ),
                onDragStarted: () {
                  setState(() {
                    _draggedItem = item;
                  });
                },
                onDragEnd: (details) {
                  setState(() {
                    _draggedItem = null;
                    _dragTargetCategory = null;
                    _dragTargetIndex = null;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ReorderableItemCard(
                    item: item,
                    index: index,
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  int _getItemIndexInCategory(ShoppingItem item, String categoryId) {
    final items = widget.itemsByCategory[categoryId] ?? [];
    return items.indexWhere((i) => i.id == item.id);
  }
}

enum _ListItemType { categoryHeader, item }

class _ListItem {
  final _ListItemType type;
  final ShoppingItem? item;
  final Category category;
  final int? itemCount;
  final bool? isExpanded;

  _ListItem({
    required this.type,
    this.item,
    required this.category,
    this.itemCount,
    this.isExpanded,
  });
}

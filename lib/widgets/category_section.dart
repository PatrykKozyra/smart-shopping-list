import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import 'reorderable_item_card.dart';

class CategorySection extends StatefulWidget {
  final Category category;
  final List<ShoppingItem> items;
  final bool isExpanded;

  const CategorySection({
    super.key,
    required this.category,
    required this.items,
    this.isExpanded = true,
  });

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    
    final items = List<ShoppingItem>.from(widget.items);
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    
    // Update orderIndex for all items in this category
    for (int i = 0; i < items.length; i++) {
      items[i] = items[i].copyWith(orderIndex: i);
    }
    
    final shoppingProvider = context.read<ShoppingProvider>();
    await shoppingProvider.reorderItems(items, widget.category.id);
    context.read<ListsProvider>().refreshCurrentList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Category header - tappable to collapse/expand
        GestureDetector(
          onTap: _toggleExpanded,
          child: Container(
            margin: const EdgeInsets.only(top: 24, bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withOpacity(0.3),
              border: Border(
                left: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 4,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isExpanded 
                      ? Icons.expand_more 
                      : Icons.chevron_right,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.category.getLocalizedName(context),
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
                    '${widget.items.length}',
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
        ),
        
        // Items - only show if expanded
        if (_isExpanded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: widget.items.length,
              onReorder: _onReorder,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                return ReorderableItemCard(
                  key: ValueKey(item.id),
                  item: item,
                  index: index,
                );
              },
            ),
          ),
      ],
    );
  }
}

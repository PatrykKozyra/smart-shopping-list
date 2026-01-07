import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';

class ItemCard extends StatelessWidget {
  final ShoppingItem item;

  const ItemCard({super.key, required this.item});

  Future<void> _toggleChecked(BuildContext context) async {
    HapticFeedback.lightImpact();
    await context.read<ShoppingProvider>().toggleComplete(item);
    context.read<ListsProvider>().refreshCurrentList();
  }

  @override
  Widget build(BuildContext context) {
    final isChecked = item.isCompleted;
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isChecked
              ? theme.colorScheme.outline.withOpacity(0.1)
              : theme.colorScheme.outline.withOpacity(0.1),
          width: 1,
        ),
      ),
      color: isChecked 
          ? theme.colorScheme.surfaceContainerHighest.withOpacity(0.3)
          : theme.colorScheme.surface,
      child: InkWell(
        onTap: () => _toggleChecked(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: [
              // Checkbox
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 12),
                child: Checkbox(
                  value: isChecked,
                  onChanged: (value) => _toggleChecked(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Item name
                      Text(
                        item.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: isChecked ? TextDecoration.lineThrough : null,
                          color: isChecked 
                              ? theme.colorScheme.onSurface.withOpacity(0.5)
                              : theme.colorScheme.onSurface,
                          fontWeight: isChecked ? FontWeight.normal : FontWeight.w600,
                          fontSize: 16,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      
                      // Details row
                      Row(
                        children: [
                          // Quantity
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isChecked
                                  ? theme.colorScheme.surfaceContainerHighest
                                  : theme.colorScheme.primaryContainer.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.quantity}x',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isChecked
                                    ? theme.colorScheme.onSurface.withOpacity(0.4)
                                    : theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                decoration: isChecked ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          
                          // Category
                          Text(
                            Categories.getById(item.categoryId)?.name ?? item.categoryId,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isChecked 
                                  ? theme.colorScheme.onSurface.withOpacity(0.35)
                                  : theme.colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 12,
                              decoration: isChecked ? TextDecoration.lineThrough : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Quantity controls
                  if (!isChecked) ...[
                    IconButton(
                      icon: Icon(
                        Icons.remove_circle_outline,
                        size: 24,
                      ),
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      onPressed: item.quantity > 1
                          ? () async {
                              HapticFeedback.selectionClick();
                              await context.read<ShoppingProvider>().updateQuantity(
                                    item,
                                    item.quantity - 1,
                                  );
                              context.read<ListsProvider>().refreshCurrentList();
                            }
                          : null,
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.add_circle_outline,
                        size: 24,
                      ),
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      onPressed: () async {
                        HapticFeedback.selectionClick();
                        await context.read<ShoppingProvider>().updateQuantity(
                              item,
                              item.quantity + 1,
                            );
                        context.read<ListsProvider>().refreshCurrentList();
                      },
                    ),
                  ],
                  
                  // Delete button
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 22,
                    ),
                    color: isChecked 
                        ? theme.colorScheme.error.withOpacity(0.5)
                        : theme.colorScheme.error,
                    onPressed: () {
                      _showDeleteDialog(context, item);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, ShoppingItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Remove "${item.name}" from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<ShoppingProvider>().deleteItem(item.id!);
              context.read<ListsProvider>().refreshCurrentList();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

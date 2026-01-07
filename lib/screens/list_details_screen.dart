import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import '../providers/theme_provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../widgets/item_card.dart';
import '../widgets/fast_add_item_sheet.dart';
import '../widgets/shopping_summary.dart';

class ListDetailsScreen extends StatefulWidget {
  final int listId;

  const ListDetailsScreen({super.key, required this.listId});

  @override
  State<ListDetailsScreen> createState() => _ListDetailsScreenState();
}

class _ListDetailsScreenState extends State<ListDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final shoppingProvider = context.read<ShoppingProvider>();
      final listsProvider = context.read<ListsProvider>();

      // Set current list
      final list = listsProvider.lists.firstWhere(
        (l) => l.id == widget.listId,
        orElse: () => listsProvider.currentList!,
      );
      listsProvider.selectList(list);
      shoppingProvider.setCurrentListId(widget.listId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<ListsProvider>(
          builder: (context, listsProvider, child) {
            final list = listsProvider.currentList;
            return Text(list?.name ?? 'Shopping List');
          },
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Dark mode toggle
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                ),
                onPressed: () {
                  themeProvider.toggleTheme();
                },
                tooltip: themeProvider.isDarkMode
                    ? 'Switch to Light Mode'
                    : 'Switch to Dark Mode',
              );
            },
          ),
          // List menu
          Consumer<ListsProvider>(
            builder: (context, listsProvider, child) {
              final list = listsProvider.currentList;
              if (list == null) return const SizedBox.shrink();

              return PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: const Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit List Name'),
                      ],
                    ),
                    onTap: () => _showEditListDialog(context, list),
                  ),
                  PopupMenuItem(
                    child: const Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete List', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                    onTap: () => _showDeleteListDialog(context, list),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, shoppingProvider, child) {
          if (shoppingProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (shoppingProvider.items.isEmpty) {
            return Column(
              children: [
                // Summary (always visible even when empty)
                const ShoppingSummary(),
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your shopping list is empty',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to add items',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          // Group items by category
          final Map<String, List<ShoppingItem>> itemsByCategory = {};
          for (var item in shoppingProvider.items) {
            final categoryId = item.categoryId;
            if (!itemsByCategory.containsKey(categoryId)) {
              itemsByCategory[categoryId] = [];
            }
            itemsByCategory[categoryId]!.add(item);
          }

          // Build list grouped by category in the predefined order
          final List<Widget> widgets = [];
          final theme = Theme.of(context);
          
          for (var category in Categories.all) {
            final categoryItems = itemsByCategory[category.id] ?? [];
            if (categoryItems.isNotEmpty) {
              // Category header with visual separation
              widgets.add(
                Container(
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
                      Expanded(
                        child: Text(
                          category.name,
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
                          '${categoryItems.length}',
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
              
              // Items in category
              for (var item in categoryItems) {
                widgets.add(
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ItemCard(item: item),
                  ),
                );
              }
            }
          }

          // Use CustomScrollView for sticky summary
          return CustomScrollView(
            slivers: [
              // Sticky summary at top
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickySummaryDelegate(
                  child: const ShoppingSummary(),
                ),
              ),
              // Items list
              SliverList(
                delegate: SliverChildListDelegate(
                  widgets,
                ),
              ),
              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 16),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FastAddItemSheet(),
    );
  }

  void _showEditListDialog(BuildContext context, list) {
    final controller = TextEditingController(text: list.name);
    
    Future.delayed(const Duration(milliseconds: 100), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Edit List Name'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'List Name',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  context.read<ListsProvider>().updateList(
                        list.copyWith(name: controller.text.trim()),
                      );
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
    });
  }

  void _showDeleteListDialog(BuildContext context, list) {
    Future.delayed(const Duration(milliseconds: 100), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete List'),
          content: Text('Are you sure you want to delete "${list.name}"?\n\nAll items in this list will be deleted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await context.read<ListsProvider>().deleteList(list.id!);
                if (context.mounted) {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Go back to lists history
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
    });
  }
}

class _StickySummaryDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickySummaryDelegate({required this.child});

  @override
  double get minExtent => 100;

  @override
  double get maxExtent => 100;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(_StickySummaryDelegate oldDelegate) {
    return child != oldDelegate.child;
  }
}

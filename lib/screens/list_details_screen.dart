import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/category_provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../widgets/fast_add_item_sheet.dart';
import '../widgets/shopping_summary.dart';
import '../widgets/category_section.dart';
import '../widgets/cross_category_reorderable_list.dart';
import '../services/preferences_service.dart';
import '../l10n/app_localizations.dart';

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
            return Text(list?.name ?? AppLocalizations.of(context)!.shoppingList);
          },
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Language toggle
          Consumer<LanguageProvider>(
            builder: (context, languageProvider, child) {
              return IconButton(
                icon: const Icon(Icons.language),
                onPressed: () {
                  languageProvider.toggleLanguage();
                },
                tooltip: AppLocalizations.of(context)!.switchLanguage,
              );
            },
          ),
          // Dark mode toggle
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              final l10n = AppLocalizations.of(context)!;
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
                    ? l10n.switchToLightMode
                    : l10n.switchToDarkMode,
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
                    child: Row(
                      children: [
                        const Icon(Icons.edit),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context)!.editListName),
                      ],
                    ),
                    onTap: () => _showEditListDialog(context, list),
                  ),
                  PopupMenuItem(
                    child: Consumer<ShoppingProvider>(
                      builder: (context, shoppingProvider, child) {
                        final autoMove = shoppingProvider.autoMoveCheckedItems;
                        return Row(
                          children: [
                            Icon(autoMove ? Icons.check_box : Icons.check_box_outline_blank),
                            const SizedBox(width: 8),
                            Text(AppLocalizations.of(context)!.autoMoveCheckedItems),
                          ],
                        );
                      },
                    ),
                    onTap: () => _toggleAutoMove(context),
                  ),
                  PopupMenuItem(
                    child: Row(
                      children: [
                        const Icon(Icons.delete, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)!.deleteList,
                          style: const TextStyle(color: Colors.red),
                        ),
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
                          AppLocalizations.of(context)!.noShoppingListsYet,
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)!.createYourFirstList,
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

          // Group items by category and sort
          final Map<String, List<ShoppingItem>> itemsByCategory = {};
          for (var item in shoppingProvider.items) {
            final categoryId = item.categoryId;
            if (!itemsByCategory.containsKey(categoryId)) {
              itemsByCategory[categoryId] = [];
            }
            itemsByCategory[categoryId]!.add(item);
          }

          // Sort items within each category by orderIndex
          for (var categoryId in itemsByCategory.keys) {
            itemsByCategory[categoryId]!.sort((a, b) {
              // If auto-move enabled, unchecked items first
              if (shoppingProvider.autoMoveCheckedItems) {
                if (a.isCompleted != b.isCompleted) {
                  return a.isCompleted ? 1 : -1;
                }
              }
              // Then by orderIndex
              return a.orderIndex.compareTo(b.orderIndex);
            });
          }

          // Build expanded state map (all categories expanded by default)
          final categoryProvider = context.read<CategoryProvider>();
          if (categoryProvider.categories.isEmpty) {
            categoryProvider.loadCategories();
          }
          final Map<String, bool> categoryExpandedState = {};
          for (var category in categoryProvider.categories) {
            if (itemsByCategory.containsKey(category.id)) {
              categoryExpandedState[category.id] = true;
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
              // Cross-category reorderable list
              SliverToBoxAdapter(
                child: CrossCategoryReorderableList(
                  itemsByCategory: itemsByCategory,
                  categoryExpandedState: categoryExpandedState,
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
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.editListName),
            content: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.listName,
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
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
                child: Text(l10n.save),
              ),
            ],
          );
        },
      );
    });
  }

  void _toggleAutoMove(BuildContext context) async {
    final shoppingProvider = context.read<ShoppingProvider>();
    final currentValue = shoppingProvider.autoMoveCheckedItems;
    await PreferencesService.instance.setAutoMoveCheckedItems(!currentValue);
    // Reload items to re-sort
    if (shoppingProvider.currentListId != null) {
      await shoppingProvider.loadItems(shoppingProvider.currentListId!);
    }
  }

  void _showDeleteListDialog(BuildContext context, list) {
    Future.delayed(const Duration(milliseconds: 100), () {
      showDialog(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(l10n.deleteList),
            content: Text('${l10n.areYouSureDeleteList} "${list.name}"?\n\n${l10n.allItemsWillBeDeleted}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.cancel),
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
                child: Text(l10n.delete),
              ),
            ],
          );
        },
      );
    });
  }
}

class _StickySummaryDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _StickySummaryDelegate({required this.child});

  @override
  double get minExtent => 120;

  @override
  double get maxExtent => 120;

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

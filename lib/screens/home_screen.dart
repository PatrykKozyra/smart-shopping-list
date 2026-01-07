import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../providers/lists_provider.dart';
import '../models/shopping_item.dart';
import '../models/category.dart';
import '../widgets/item_card.dart';
import '../widgets/add_item_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final listsProvider = context.read<ListsProvider>();
      final shoppingProvider = context.read<ShoppingProvider>();
      
      // Load lists
      await listsProvider.loadLists();
      
      // If no lists exist, create a default one
      if (listsProvider.lists.isEmpty) {
        await listsProvider.createList('My Shopping List');
      }
      
      // Select the first list and load its items
      if (listsProvider.currentList != null) {
        shoppingProvider.setCurrentListId(listsProvider.currentList!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<ShoppingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.items.isEmpty) {
            return Center(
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
            );
          }

          // Group items by category
          final Map<String, List<ShoppingItem>> itemsByCategory = {};
          for (var item in provider.items) {
            final categoryId = item.categoryId;
            if (!itemsByCategory.containsKey(categoryId)) {
              itemsByCategory[categoryId] = [];
            }
            itemsByCategory[categoryId]!.add(item);
          }

          // Build list grouped by category in the predefined order
          final List<Widget> widgets = [];
          for (var category in Categories.all) {
            final categoryItems = itemsByCategory[category.id] ?? [];
            if (categoryItems.isNotEmpty) {
              widgets.add(
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ),
              );
              for (var item in categoryItems) {
                widgets.add(ItemCard(item: item));
              }
            }
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: widgets,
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
    showDialog(
      context: context,
      builder: (context) => const AddItemDialog(),
    );
  }
}

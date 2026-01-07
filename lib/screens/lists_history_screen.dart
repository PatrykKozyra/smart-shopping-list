import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/lists_provider.dart';
import '../providers/shopping_provider.dart';
import '../providers/theme_provider.dart';
import '../models/shopping_list.dart';
import '../services/notification_service.dart';
import 'create_list_screen.dart';
import 'list_details_screen.dart';
import 'statistics_screen.dart';

class ListsHistoryScreen extends StatefulWidget {
  const ListsHistoryScreen({super.key});

  @override
  State<ListsHistoryScreen> createState() => _ListsHistoryScreenState();
}

class _ListsHistoryScreenState extends State<ListsHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListsProvider>().loadLists();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Lists'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StatisticsScreen(),
                ),
              );
            },
            tooltip: 'Statistics & Insights',
          ),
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
        ],
      ),
      body: Consumer<ListsProvider>(
        builder: (context, listsProvider, child) {
          if (listsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (listsProvider.lists.isEmpty) {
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
                    'No shopping lists yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first list',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: listsProvider.lists.length,
            itemBuilder: (context, index) {
              final list = listsProvider.lists[index];
              return _ListCard(list: list);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateListScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New List'),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final ShoppingList list;

  const _ListCard({required this.list});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Select this list and navigate to details
          context.read<ListsProvider>().selectList(list);
          context.read<ShoppingProvider>().setCurrentListId(list.id);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ListDetailsScreen(listId: list.id!),
            ),
          );
        },
        onLongPress: () {
          _showListOptionsMenu(context, list);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          list.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (list.isScheduled && list.scheduledDate != null) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 14,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Scheduled: ${dateFormat.format(list.scheduledDate!)} at ${timeFormat.format(list.scheduledDate!)}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, size: 20),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Row(
                          children: [
                            Icon(Icons.copy),
                            SizedBox(width: 8),
                            Text('Duplicate List'),
                          ],
                        ),
                        onTap: () => _duplicateList(context, list),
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
                  ),
                  if (list.isCompleted)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Completed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${list.totalItemCount} items',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(
                    Icons.check_circle_outline,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${list.activeItemCount} remaining',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Created: ${dateFormat.format(list.createdAt)} at ${timeFormat.format(list.createdAt)}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showListOptionsMenu(BuildContext context, ShoppingList list) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Duplicate List'),
              onTap: () {
                Navigator.pop(context);
                _duplicateList(context, list);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteListDialog(BuildContext context, ShoppingList list) {
    Future.delayed(const Duration(milliseconds: 100), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Shopping List'),
          content: Text(
            'Are you sure you want to delete "${list.name}"?\n\n'
            'This action cannot be undone. All items in this list will be permanently deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final listsProvider = context.read<ListsProvider>();
                final shoppingProvider = context.read<ShoppingProvider>();
                final listName = list.name;
                
                // Close dialog first
                Navigator.pop(context);
                
                // Cancel notification if scheduled
                if (list.id != null) {
                  await NotificationService.instance.cancelNotification(list.id!);
                }
                
                // Delete the list
                await listsProvider.deleteList(list.id!);
                
                // If this was the current list, clear it
                if (shoppingProvider.currentListId == list.id) {
                  shoppingProvider.setCurrentListId(null);
                }
                
                // Show success message
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('List "$listName" deleted'),
                      duration: const Duration(seconds: 2),
                    ),
                  );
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

  Future<void> _duplicateList(BuildContext context, ShoppingList list) async {
    try {
      final listsProvider = context.read<ListsProvider>();
      final shoppingProvider = context.read<ShoppingProvider>();
      
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      
      // Duplicate the list
      final duplicatedList = await listsProvider.duplicateList(list.id!);
      
      // Set as current and navigate to it
      shoppingProvider.setCurrentListId(duplicatedList.id);
      
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        
        // Navigate to the duplicated list
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ListDetailsScreen(listId: duplicatedList.id!),
          ),
        );
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('List "${duplicatedList.name}" created'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error duplicating list: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}

# Shopping Lists - Example Usage

This document shows how to use the shopping lists data models and storage service.

## Models Overview

### ShoppingList
- `id`: Unique identifier (auto-generated)
- `name`: List name
- `createdAt`: Creation timestamp
- `items`: List of ShoppingItem objects
- Helper properties: `activeItemCount`, `totalItemCount`, `isCompleted`

### ShoppingItem
- `id`: Unique identifier (auto-generated)
- `listId`: ID of the parent shopping list
- `name`: Item name
- `quantity`: Item quantity
- `isCompleted`: Whether item is checked/in cart
- `categoryId`: Category ID (from Categories)
- `createdAt`: Creation timestamp

## Database Service Usage

### Initialize Database
```dart
await DatabaseService.instance.init();
```

### Shopping Lists Operations

#### Create a new list
```dart
final list = ShoppingList(name: 'Weekly Groceries');
final listId = await DatabaseService.instance.insertList(list);
```

#### Get all lists
```dart
final lists = await DatabaseService.instance.getAllLists();
```

#### Get list by ID
```dart
final list = await DatabaseService.instance.getListById(1);
```

#### Get list with all its items
```dart
final listWithItems = await DatabaseService.instance.getListWithItems(1);
print('List: ${listWithItems.name}');
print('Items: ${listWithItems.items.length}');
```

#### Get all lists with their items
```dart
final listsWithItems = await DatabaseService.instance.getAllListsWithItems();
for (var list in listsWithItems) {
  print('${list.name}: ${list.items.length} items');
}
```

#### Update list
```dart
final updatedList = list.copyWith(name: 'Updated Name');
await DatabaseService.instance.updateList(updatedList);
```

#### Delete list (items are deleted automatically via CASCADE)
```dart
await DatabaseService.instance.deleteList(1);
```

### Shopping Items Operations

#### Add item to a list
```dart
final item = ShoppingItem(
  listId: 1,
  name: 'Milk',
  quantity: 2,
  categoryId: Categories.NABIAL.id,
);
final itemId = await DatabaseService.instance.insertItem(item);
```

#### Get items for a specific list
```dart
final items = await DatabaseService.instance.getItemsByListId(1);
```

#### Get all items (across all lists)
```dart
final allItems = await DatabaseService.instance.getAllItems();
```

#### Update item
```dart
final updatedItem = item.copyWith(
  quantity: 3,
  isCompleted: true,
);
await DatabaseService.instance.updateItem(updatedItem);
```

#### Delete item
```dart
await DatabaseService.instance.deleteItem(itemId);
```

## Provider Usage (Recommended)

### Setup in main.dart
```dart
import 'package:provider/provider.dart';
import 'providers/lists_provider.dart';
import 'providers/shopping_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.init();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ListsProvider()),
        ChangeNotifierProvider(create: (_) => ShoppingProvider()),
      ],
      child: MyApp(),
    ),
  );
}
```

### Using ListsProvider
```dart
// Load all lists
await context.read<ListsProvider>().loadLists();

// Get current lists
final lists = context.watch<ListsProvider>().lists;
final currentList = context.watch<ListsProvider>().currentList;

// Create new list
await context.read<ListsProvider>().createList('New List');

// Select a list
context.read<ListsProvider>().selectList(lists.first);

// Delete a list
await context.read<ListsProvider>().deleteList(listId);
```

### Using ShoppingProvider
```dart
// Set current list and load items
context.read<ShoppingProvider>().setCurrentListId(1);

// Get items for current list
final items = context.watch<ShoppingProvider>().items;

// Add item to current list
await context.read<ShoppingProvider>().addItem(
  'Bread',
  1,
  Categories.PIECZYWO.id,
);

// Toggle item completion
await context.read<ShoppingProvider>().toggleComplete(item);

// Update quantity
await context.read<ShoppingProvider>().updateQuantity(item, 3);

// Delete item
await context.read<ShoppingProvider>().deleteItem(itemId);
```

## Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/shopping_list.dart';
import 'models/category.dart';
import 'providers/lists_provider.dart';
import 'providers/shopping_provider.dart';

class ShoppingListsExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Shopping Lists')),
      body: Column(
        children: [
          // Lists section
          Expanded(
            flex: 1,
            child: Consumer<ListsProvider>(
              builder: (context, listsProvider, child) {
                if (listsProvider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }
                
                return ListView.builder(
                  itemCount: listsProvider.lists.length,
                  itemBuilder: (context, index) {
                    final list = listsProvider.lists[index];
                    return ListTile(
                      title: Text(list.name),
                      subtitle: Text('${list.totalItemCount} items'),
                      onTap: () {
                        listsProvider.selectList(list);
                        context.read<ShoppingProvider>()
                          .setCurrentListId(list.id);
                      },
                    );
                  },
                );
              },
            ),
          ),
          
          Divider(),
          
          // Items section
          Expanded(
            flex: 2,
            child: Consumer<ShoppingProvider>(
              builder: (context, shoppingProvider, child) {
                if (shoppingProvider.isLoading) {
                  return Center(child: CircularProgressIndicator());
                }
                
                return ListView.builder(
                  itemCount: shoppingProvider.items.length,
                  itemBuilder: (context, index) {
                    final item = shoppingProvider.items[index];
                    return CheckboxListTile(
                      title: Text(item.name),
                      subtitle: Text('Qty: ${item.quantity}'),
                      value: item.isCompleted,
                      onChanged: (_) {
                        shoppingProvider.toggleComplete(item);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Create new list
          await context.read<ListsProvider>().createList('New List');
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
```

## Data Persistence

All data is stored locally using SQLite:
- **Location**: App's private database directory
- **Database**: `shopping_app.db`
- **Tables**: 
  - `shopping_lists` - Stores shopping lists
  - `shopping_items` - Stores items with foreign key to lists
- **Persistence**: Data survives app restarts, uninstalls, etc.

## Migration

The database automatically migrates from older versions:
- **Version 1 → 2**: Adds categoryId column
- **Version 2 → 3**: Adds shopping_lists table and listId to items

Existing data is automatically migrated when the app is updated.

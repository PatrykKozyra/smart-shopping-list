import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/shopping_item.dart';
import '../models/shopping_list.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('shopping_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 7,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Create shopping_lists table
    await db.execute('''
      CREATE TABLE shopping_lists (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        scheduledDate INTEGER
      )
    ''');

    // Create shopping_items table
    await db.execute('''
      CREATE TABLE shopping_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        listId INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        categoryId TEXT NOT NULL DEFAULT 'inne',
        orderIndex INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        FOREIGN KEY (listId) REFERENCES shopping_lists(id) ON DELETE CASCADE
      )
    ''');

    // Create index for faster queries
    await db.execute('''
      CREATE INDEX idx_items_listId ON shopping_items(listId)
    ''');

    // Create categories table for custom categories
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        sortOrder INTEGER NOT NULL,
        isPredefined INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Insert predefined categories with their default sort order
    final predefinedCategories = [
      {'id': 'inne', 'name': 'INNE', 'sortOrder': 0, 'isPredefined': 1},
      {'id': 'pieczywo', 'name': 'PIECZYWO', 'sortOrder': 1, 'isPredefined': 1},
      {'id': 'owoce', 'name': 'OWOCE', 'sortOrder': 2, 'isPredefined': 1},
      {'id': 'warzywa', 'name': 'WARZYWA', 'sortOrder': 3, 'isPredefined': 1},
      {'id': 'puszki_sloiki', 'name': 'PUSZKI / SLOIKI', 'sortOrder': 4, 'isPredefined': 1},
      {'id': 'przyprawy', 'name': 'PRZYPRAWY', 'sortOrder': 5, 'isPredefined': 1},
      {'id': 'olej_oliwa', 'name': 'OLEJ / OLIWA', 'sortOrder': 6, 'isPredefined': 1},
      {'id': 'dania_gotowe', 'name': 'DANIA GOTOWE', 'sortOrder': 7, 'isPredefined': 1},
      {'id': 'slodycze', 'name': 'SLODYCZE', 'sortOrder': 8, 'isPredefined': 1},
      {'id': 'sery_wedliny', 'name': 'SERY / WEDLINY', 'sortOrder': 9, 'isPredefined': 1},
      {'id': 'nabial', 'name': 'NABIAL', 'sortOrder': 10, 'isPredefined': 1},
      {'id': 'mieso_ryby', 'name': 'MIESO / RYBY', 'sortOrder': 11, 'isPredefined': 1},
      {'id': 'makarony_kasze_ryze', 'name': 'MAKARONY / KASZE / RYZE', 'sortOrder': 12, 'isPredefined': 1},
      {'id': 'mrozonki', 'name': 'MROZONKI', 'sortOrder': 13, 'isPredefined': 1},
      {'id': 'orzechy_suszone_owoce', 'name': 'ORZECHY / SUSZONE OWOCE', 'sortOrder': 14, 'isPredefined': 1},
      {'id': 'slone', 'name': 'SLONE', 'sortOrder': 15, 'isPredefined': 1},
      {'id': 'alkohole', 'name': 'ALKOHOLE', 'sortOrder': 16, 'isPredefined': 1},
      {'id': 'napoje', 'name': 'NAPOJE', 'sortOrder': 17, 'isPredefined': 1},
      {'id': 'chemia', 'name': 'CHEMIA', 'sortOrder': 18, 'isPredefined': 1},
    ];

    for (var category in predefinedCategories) {
      await db.insert('categories', category);
    }
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Migration from version 1 to 2: Add categoryId
      await db.execute('''
        ALTER TABLE shopping_items 
        ADD COLUMN categoryId TEXT
      ''');
      await db.update(
        'shopping_items',
        {'categoryId': 'inne'},
        where: 'categoryId IS NULL',
      );
    }

    if (oldVersion < 3) {
      // Migration from version 2 to 3: Add shopping lists support
      // Step 1: Create shopping_lists table
      await db.execute('''
        CREATE TABLE shopping_lists (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          createdAt INTEGER NOT NULL
        )
      ''');

      // Step 2: Create a default list and migrate existing items
      final defaultListId = await db.insert('shopping_lists', {
        'name': 'My Shopping List',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });

      // Step 3: Add listId column to shopping_items
      await db.execute('''
        ALTER TABLE shopping_items 
        ADD COLUMN listId INTEGER
      ''');

      // Step 4: Assign all existing items to the default list
      await db.update(
        'shopping_items',
        {'listId': defaultListId},
        where: 'listId IS NULL',
      );

      // Step 5: Create index
      await db.execute('''
        CREATE INDEX idx_items_listId ON shopping_items(listId)
      ''');
    }

    if (oldVersion < 4) {
      // Migration from version 3 to 4: Add orderIndex
      await db.execute('''
        ALTER TABLE shopping_items 
        ADD COLUMN orderIndex INTEGER DEFAULT 0
      ''');
      // Set orderIndex based on createdAt for existing items
      await db.execute('''
        UPDATE shopping_items 
        SET orderIndex = (
          SELECT COUNT(*) 
          FROM shopping_items s2 
          WHERE s2.listId = shopping_items.listId 
          AND s2.categoryId = shopping_items.categoryId
          AND (s2.createdAt < shopping_items.createdAt 
               OR (s2.createdAt = shopping_items.createdAt AND s2.id < shopping_items.id))
        )
      ''');
    }

    if (oldVersion < 5) {
      // Migration from version 4 to 5: Add isFavorite
      await db.execute('''
        ALTER TABLE shopping_items 
        ADD COLUMN isFavorite INTEGER DEFAULT 0
      ''');
    }

    if (oldVersion < 6) {
      // Migration from version 5 to 6: Add scheduledDate
      await db.execute('''
        ALTER TABLE shopping_lists 
        ADD COLUMN scheduledDate INTEGER
      ''');
    }

    if (oldVersion < 7) {
      // Migration from version 6 to 7: Add categories table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          sortOrder INTEGER NOT NULL,
          isPredefined INTEGER NOT NULL DEFAULT 0
        )
      ''');

      // Insert predefined categories if they don't exist
      final predefinedCategories = [
        {'id': 'inne', 'name': 'INNE', 'sortOrder': 0, 'isPredefined': 1},
        {'id': 'pieczywo', 'name': 'PIECZYWO', 'sortOrder': 1, 'isPredefined': 1},
        {'id': 'owoce', 'name': 'OWOCE', 'sortOrder': 2, 'isPredefined': 1},
        {'id': 'warzywa', 'name': 'WARZYWA', 'sortOrder': 3, 'isPredefined': 1},
        {'id': 'puszki_sloiki', 'name': 'PUSZKI / SLOIKI', 'sortOrder': 4, 'isPredefined': 1},
        {'id': 'przyprawy', 'name': 'PRZYPRAWY', 'sortOrder': 5, 'isPredefined': 1},
        {'id': 'olej_oliwa', 'name': 'OLEJ / OLIWA', 'sortOrder': 6, 'isPredefined': 1},
        {'id': 'dania_gotowe', 'name': 'DANIA GOTOWE', 'sortOrder': 7, 'isPredefined': 1},
        {'id': 'slodycze', 'name': 'SLODYCZE', 'sortOrder': 8, 'isPredefined': 1},
        {'id': 'sery_wedliny', 'name': 'SERY / WEDLINY', 'sortOrder': 9, 'isPredefined': 1},
        {'id': 'nabial', 'name': 'NABIAL', 'sortOrder': 10, 'isPredefined': 1},
        {'id': 'mieso_ryby', 'name': 'MIESO / RYBY', 'sortOrder': 11, 'isPredefined': 1},
        {'id': 'makarony_kasze_ryze', 'name': 'MAKARONY / KASZE / RYZE', 'sortOrder': 12, 'isPredefined': 1},
        {'id': 'mrozonki', 'name': 'MROZONKI', 'sortOrder': 13, 'isPredefined': 1},
        {'id': 'orzechy_suszone_owoce', 'name': 'ORZECHY / SUSZONE OWOCE', 'sortOrder': 14, 'isPredefined': 1},
        {'id': 'slone', 'name': 'SLONE', 'sortOrder': 15, 'isPredefined': 1},
        {'id': 'alkohole', 'name': 'ALKOHOLE', 'sortOrder': 16, 'isPredefined': 1},
        {'id': 'napoje', 'name': 'NAPOJE', 'sortOrder': 17, 'isPredefined': 1},
        {'id': 'chemia', 'name': 'CHEMIA', 'sortOrder': 18, 'isPredefined': 1},
      ];

      for (var category in predefinedCategories) {
        // Check if category already exists
        final existing = await db.query(
          'categories',
          where: 'id = ?',
          whereArgs: [category['id']],
        );
        if (existing.isEmpty) {
          await db.insert('categories', category);
        }
      }
    }
  }

  // ========== Shopping Lists CRUD ==========

  Future<int> insertList(ShoppingList list) async {
    final db = await database;
    return await db.insert('shopping_lists', list.toMap());
  }

  Future<List<ShoppingList>> getAllLists() async {
    final db = await database;
    final maps = await db.query(
      'shopping_lists',
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => ShoppingList.fromMap(map)).toList();
  }

  Future<ShoppingList?> getListById(int id) async {
    final db = await database;
    final maps = await db.query(
      'shopping_lists',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ShoppingList.fromMap(maps.first);
  }

  Future<int> updateList(ShoppingList list) async {
    final db = await database;
    return await db.update(
      'shopping_lists',
      list.toMap(),
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  Future<int> deleteList(int id) async {
    final db = await database;
    // Items will be deleted automatically due to CASCADE
    return await db.delete(
      'shopping_lists',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ========== Shopping Items CRUD ==========

  Future<int> insertItem(ShoppingItem item) async {
    final db = await database;
    return await db.insert('shopping_items', item.toMap());
  }

  Future<List<ShoppingItem>> getItemsByListId(int listId) async {
    final db = await database;
    final maps = await db.query(
      'shopping_items',
      where: 'listId = ?',
      whereArgs: [listId],
      orderBy: 'categoryId, orderIndex, createdAt',
    );
    return maps.map((map) => ShoppingItem.fromMap(map)).toList();
  }

  Future<List<ShoppingItem>> getAllItems() async {
    final db = await database;
    final maps = await db.query(
      'shopping_items',
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => ShoppingItem.fromMap(map)).toList();
  }

  Future<int> updateItem(ShoppingItem item) async {
    final db = await database;
    return await db.update(
      'shopping_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete(
      'shopping_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ========== Helper Methods ==========

  Future<ShoppingList> getListWithItems(int listId) async {
    final list = await getListById(listId);
    if (list == null) {
      throw Exception('List not found');
    }
    final items = await getItemsByListId(listId);
    return list.copyWith(items: items);
  }

  Future<List<ShoppingList>> getAllListsWithItems() async {
    final lists = await getAllLists();
    final List<ShoppingList> listsWithItems = [];
    for (var list in lists) {
      final items = await getItemsByListId(list.id!);
      listsWithItems.add(list.copyWith(items: items));
    }
    return listsWithItems;
  }

  Future<int> duplicateList(int sourceListId, String newListName) async {
    // Get source list with items
    final sourceList = await getListWithItems(sourceListId);
    
    // Create new list
    final newList = ShoppingList(name: newListName);
    final newListId = await insertList(newList);
    
    // Copy all items to new list
    for (var item in sourceList.items) {
      final newItem = item.copyWith(
        id: null, // New item, no ID yet
        listId: newListId,
        isCompleted: false, // Reset checked state
        createdAt: DateTime.now(), // New creation time
      );
      await insertItem(newItem);
    }
    
    return newListId;
  }

  // Get item name suggestions based on history
  Future<List<String>> getItemNameSuggestions(String query, {int limit = 5}) async {
    if (query.trim().isEmpty) {
      // Return most frequently used items when query is empty
      final db = await database;
      final maps = await db.rawQuery('''
        SELECT name, COUNT(*) as count
        FROM shopping_items
        GROUP BY LOWER(TRIM(name))
        ORDER BY count DESC, MAX(createdAt) DESC
        LIMIT ?
      ''', [limit]);
      return maps.map((map) => map['name'] as String).toList();
    } else {
      // Return items matching the query, ordered by frequency and recency
      final db = await database;
      final searchQuery = '%${query.trim().toLowerCase()}%';
      final maps = await db.rawQuery('''
        SELECT name, COUNT(*) as count, MAX(createdAt) as lastUsed
        FROM shopping_items
        WHERE LOWER(TRIM(name)) LIKE ?
        GROUP BY LOWER(TRIM(name))
        ORDER BY count DESC, lastUsed DESC
        LIMIT ?
      ''', [searchQuery, limit]);
      return maps.map((map) => map['name'] as String).toList();
    }
  }

  Future<void> updateItemOrder(int itemId, int newOrderIndex) async {
    final db = await database;
    await db.update(
      'shopping_items',
      {'orderIndex': newOrderIndex},
      where: 'id = ?',
      whereArgs: [itemId],
    );
  }

  Future<void> updateItemsOrder(List<ShoppingItem> items) async {
    final db = await database;
    final batch = db.batch();
    for (var item in items) {
      batch.update(
        'shopping_items',
        {'orderIndex': item.orderIndex},
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ========== Statistics ==========

  Future<List<Map<String, dynamic>>> getMostBoughtItems({int limit = 10}) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        name,
        COUNT(*) as count,
        SUM(quantity) as totalQuantity
      FROM shopping_items
      GROUP BY LOWER(TRIM(name))
      ORDER BY count DESC, totalQuantity DESC
      LIMIT ?
    ''', [limit]);
    return maps;
  }

  Future<int> getTotalListsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM shopping_lists');
    return result.first['count'] as int;
  }

  Future<int> getTotalItemsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM shopping_items');
    return result.first['count'] as int;
  }

  Future<double> getAverageListSize() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        AVG(item_count) as avg
      FROM (
        SELECT listId, COUNT(*) as item_count
        FROM shopping_items
        GROUP BY listId
      )
    ''');
    final avg = result.first['avg'];
    return avg != null ? (avg as num).toDouble() : 0.0;
  }

  Future<List<Map<String, dynamic>>> getShoppingFrequency() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        DATE(createdAt / 1000, 'unixepoch') as date,
        COUNT(*) as count
      FROM shopping_lists
      GROUP BY DATE(createdAt / 1000, 'unixepoch')
      ORDER BY date DESC
      LIMIT 30
    ''');
    return maps;
  }

  // ========== Categories CRUD ==========

  Future<List<Map<String, dynamic>>> getAllCategories() async {
    final db = await database;
    final maps = await db.query(
      'categories',
      orderBy: 'sortOrder ASC',
    );
    return maps;
  }

  Future<Map<String, dynamic>?> getCategoryById(String id) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first;
  }

  Future<String> insertCategory(String name) async {
    final db = await database;
    // Generate a unique ID based on timestamp
    final id = 'custom_${DateTime.now().millisecondsSinceEpoch}';
    // Get max sortOrder and add 1
    final maxOrderResult = await db.rawQuery('SELECT MAX(sortOrder) as maxOrder FROM categories');
    final maxOrder = maxOrderResult.first['maxOrder'] as int? ?? -1;
    
    await db.insert('categories', {
      'id': id,
      'name': name,
      'sortOrder': maxOrder + 1,
      'isPredefined': 0,
    });
    return id;
  }

  Future<int> updateCategory(String id, String name) async {
    final db = await database;
    return await db.update(
      'categories',
      {'name': name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteCategory(String id) async {
    final db = await database;
    // Check if category is predefined
    final category = await getCategoryById(id);
    if (category != null && (category['isPredefined'] as int) == 1) {
      throw Exception('Cannot delete predefined category');
    }
    
    // Move items in this category to "INNE" (Other)
    await db.update(
      'shopping_items',
      {'categoryId': 'inne'},
      where: 'categoryId = ?',
      whereArgs: [id],
    );
    
    // Delete the category
    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateCategoryOrder(List<String> categoryIds) async {
    final db = await database;
    final batch = db.batch();
    for (int i = 0; i < categoryIds.length; i++) {
      batch.update(
        'categories',
        {'sortOrder': i},
        where: 'id = ?',
        whereArgs: [categoryIds[i]],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> init() async {
    await database;
  }
}

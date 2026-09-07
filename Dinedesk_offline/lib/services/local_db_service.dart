import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class LocalDbService {
  static Database? _database;

  // Web in-memory fallback cache
  static final List<MenuCategory> _webCategories = [];
  static final List<MenuItem> _webMenuItems = [];
  static final List<TableModel> _webTables = [];
  static final List<OrderModel> _webOrders = [];
  static final List<InventoryModel> _webInventory = [];

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'dinedesk_pos.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _migrateOrdersTable(db);
    }
    if (oldVersion < 3) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS day_closings(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            business_date TEXT,
            opening_cash REAL,
            expected_cash REAL,
            actual_cash REAL,
            cash_difference REAL,
            total_sales REAL,
            cash_sales REAL,
            card_sales REAL,
            online_sales REAL,
            total_expenses REAL,
            notes TEXT,
            closed_at TEXT
          )
        ''');
      } catch (e) {
        if (kDebugMode) print('Upgrade to v3 error: $e');
      }
    }
  }

  Future<void> _migrateOrdersTable(Database db) async {
    try {
      List<Map<String, dynamic>> columns = await db.rawQuery("PRAGMA table_info(orders)");
      Set<String> columnNames = columns.map((c) => c['name'].toString()).toSet();

      if (!columnNames.contains('rider_name')) {
        await db.execute("ALTER TABLE orders ADD COLUMN rider_name TEXT");
      }
      if (!columnNames.contains('extra_charges')) {
        await db.execute("ALTER TABLE orders ADD COLUMN extra_charges REAL DEFAULT 0");
      }
      if (!columnNames.contains('discount_type')) {
        await db.execute("ALTER TABLE orders ADD COLUMN discount_type TEXT DEFAULT 'fixed'");
      }
      if (!columnNames.contains('discount_amount')) {
        await db.execute("ALTER TABLE orders ADD COLUMN discount_amount REAL DEFAULT 0");
      }
      if (!columnNames.contains('discount')) {
        await db.execute("ALTER TABLE orders ADD COLUMN discount REAL DEFAULT 0");
      }
      if (!columnNames.contains('is_updated')) {
        await db.execute("ALTER TABLE orders ADD COLUMN is_updated INTEGER DEFAULT 0");
      }
    } catch (e) {
      if (kDebugMode) print('Migration Error: $e');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY,
        name TEXT,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE menu_items(
        id INTEGER PRIMARY KEY,
        category_id INTEGER,
        name TEXT,
        description TEXT,
        price REAL,
        cost_price REAL,
        stock_quantity INTEGER,
        image TEXT,
        is_deal INTEGER,
        variants_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE tables(
        id INTEGER PRIMARY KEY,
        table_number TEXT,
        capacity INTEGER,
        status TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS day_closings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        business_date TEXT,
        opening_cash REAL,
        expected_cash REAL,
        actual_cash REAL,
        cash_difference REAL,
        total_sales REAL,
        cash_sales REAL,
        card_sales REAL,
        online_sales REAL,
        total_expenses REAL,
        notes TEXT,
        closed_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE orders(
        local_id TEXT PRIMARY KEY,
        server_id INTEGER,
        table_id INTEGER,
        order_type TEXT,
        customer_name TEXT,
        customer_phone TEXT,
        delivery_address TEXT,
        rider_name TEXT,
        subtotal REAL,
        tax REAL,
        delivery_fee REAL,
        extra_charges REAL,
        discount_type TEXT,
        discount_amount REAL,
        discount REAL,
        total REAL,
        payment_method TEXT,
        payment_status TEXT,
        status TEXT,
        synced INTEGER,
        is_updated INTEGER,
        created_at TEXT,
        items_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE inventory(
        id INTEGER PRIMARY KEY,
        name TEXT,
        unit TEXT,
        quantity REAL,
        min_quantity REAL,
        expiry_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL,
        category TEXT,
        date TEXT,
        notes TEXT
      )
    ''');
  }

  // --- Categories ---
  Future<void> saveCategories(List<MenuCategory> categories) async {
    if (kIsWeb) {
      _webCategories.clear();
      _webCategories.addAll(categories);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('categories');
    for (var c in categories) {
      batch.insert('categories', c.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<MenuCategory>> getCategories() async {
    if (kIsWeb) return List.from(_webCategories);
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return maps.map((m) => MenuCategory.fromJson(m)).toList();
  }

  // --- Menu Items ---
  Future<void> saveMenuItems(List<MenuItem> items) async {
    if (kIsWeb) {
      _webMenuItems.clear();
      _webMenuItems.addAll(items);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('menu_items');
    for (var item in items) {
      Map<String, dynamic> row = item.toJson();
      row['variants_json'] = jsonEncode(item.variants.map((v) => v.toJson()).toList());
      row.remove('variants');
      batch.insert('menu_items', row, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<MenuItem>> getMenuItems() async {
    if (kIsWeb) return List.from(_webMenuItems);
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('menu_items');
    return maps.map((m) {
      Map<String, dynamic> mutableMap = Map<String, dynamic>.from(m);
      if (mutableMap['variants_json'] != null) {
        mutableMap['variants'] = jsonDecode(mutableMap['variants_json']);
      }
      return MenuItem.fromJson(mutableMap);
    }).toList();
  }

  // --- Tables ---
  Future<void> saveTables(List<TableModel> tables) async {
    if (kIsWeb) {
      _webTables.clear();
      _webTables.addAll(tables);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('tables');
    for (var t in tables) {
      batch.insert('tables', t.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<TableModel>> getTables() async {
    if (kIsWeb) return List.from(_webTables);
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('tables');
    return maps.map((m) => TableModel.fromJson(m)).toList();
  }

  // --- Orders ---
  Future<void> saveOrder(OrderModel order) async {
    if (kIsWeb) {
      _webOrders.removeWhere((o) => o.localId == order.localId);
      _webOrders.insert(0, order);
      return;
    }
    final db = await database;
    if (db == null) return;
    Map<String, dynamic> row = order.toJson();
    row['items_json'] = jsonEncode(order.items.map((i) => i.toJson()).toList());
    row.remove('items');

    try {
      await db.insert('orders', row, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      await _migrateOrdersTable(db);
      try {
        await db.insert('orders', row, conflictAlgorithm: ConflictAlgorithm.replace);
      } catch (err) {
        if (kDebugMode) print('saveOrder retry error: $err');
      }
    }
  }

  Future<List<OrderModel>> getOrders() async {
    if (kIsWeb) return List.from(_webOrders);
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('orders', orderBy: 'created_at DESC');
    return maps.map((m) {
      Map<String, dynamic> mutableMap = Map<String, dynamic>.from(m);
      if (mutableMap['items_json'] != null) {
        mutableMap['items'] = jsonDecode(mutableMap['items_json']);
      }
      return OrderModel.fromJson(mutableMap);
    }).toList();
  }

  Future<List<OrderModel>> getUnsyncedOrders() async {
    if (kIsWeb) return _webOrders.where((o) => !o.synced).toList();
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('orders', where: 'synced = 0');
    return maps.map((m) {
      Map<String, dynamic> mutableMap = Map<String, dynamic>.from(m);
      if (mutableMap['items_json'] != null) {
        mutableMap['items'] = jsonDecode(mutableMap['items_json']);
      }
      return OrderModel.fromJson(mutableMap);
    }).toList();
  }

  Future<void> markOrdersAsSynced(dynamic syncedItems) async {
    List<Map<String, dynamic>> itemsToSync = [];
    if (syncedItems is List) {
      for (var item in syncedItems) {
        if (item is Map<String, dynamic>) {
          itemsToSync.add(item);
        } else if (item is Map) {
          itemsToSync.add(Map<String, dynamic>.from(item));
        } else if (item is String) {
          itemsToSync.add({'local_id': item});
        }
      }
    }

    if (kIsWeb) {
      for (var item in itemsToSync) {
        String? id = item['local_id']?.toString();
        int? serverId = item['server_id'] != null ? int.tryParse(item['server_id'].toString()) : null;
        if (id != null) {
          int idx = _webOrders.indexWhere((o) => o.localId == id);
          if (idx > -1) {
            OrderModel old = _webOrders[idx];
            _webOrders[idx] = OrderModel(
              localId: old.localId,
              serverId: serverId ?? old.serverId,
              tableId: old.tableId,
              orderType: old.orderType,
              customerName: old.customerName,
              customerPhone: old.customerPhone,
              deliveryAddress: old.deliveryAddress,
              subtotal: old.subtotal,
              tax: old.tax,
              deliveryFee: old.deliveryFee,
              total: old.total,
              paymentMethod: old.paymentMethod,
              paymentStatus: old.paymentStatus,
              status: old.status,
              synced: true,
              createdAt: old.createdAt,
              items: old.items,
            );
          }
        }
      }
      return;
    }

    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    for (var item in itemsToSync) {
      String? id = item['local_id']?.toString();
      int? serverId = item['server_id'] != null ? int.tryParse(item['server_id'].toString()) : null;
      if (id != null) {
        Map<String, dynamic> updateData = {'synced': 1};
        if (serverId != null) {
          updateData['server_id'] = serverId;
        }
        batch.update('orders', updateData, where: 'local_id = ?', whereArgs: [id]);
      }
    }
    await batch.commit(noResult: true);
  }

  // --- Inventory ---
  Future<void> saveInventoryItem(InventoryModel item) async {
    if (kIsWeb) {
      int idx = _webInventory.indexWhere((i) => i.id == item.id);
      if (idx > -1) {
        _webInventory[idx] = item;
      } else {
        _webInventory.add(item);
      }
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.insert('inventory', item.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteInventoryItem(int id) async {
    if (kIsWeb) {
      _webInventory.removeWhere((i) => i.id == id);
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }

  // --- Sequential Order Numbering ---
  Future<String> getNextLocalOrderNumber() async {
    int maxNum = 100;
    if (kIsWeb) {
      for (var o in _webOrders) {
        int? serverId = o.serverId;
        if (serverId != null && serverId > maxNum && serverId < 1000000) maxNum = serverId;
        int? parsed = int.tryParse(o.localId);
        if (parsed != null && parsed > maxNum && parsed < 1000000) maxNum = parsed;
      }
      return (maxNum + 1).toString();
    }
    final db = await database;
    if (db == null) return (maxNum + 1).toString();

    try {
      final List<Map<String, dynamic>> result = await db.rawQuery(
        "SELECT MAX(server_id) as max_server FROM orders WHERE server_id < 1000000"
      );
      if (result.isNotEmpty && result.first['max_server'] != null) {
        int maxServer = int.tryParse(result.first['max_server'].toString()) ?? 0;
        if (maxServer > maxNum && maxServer < 1000000) maxNum = maxServer;
      }

      final List<Map<String, dynamic>> localOrders = await db.query('orders', columns: ['local_id']);
      for (var row in localOrders) {
        String lid = row['local_id']?.toString() ?? '';
        int? parsed = int.tryParse(lid);
        if (parsed != null && parsed > maxNum && parsed < 1000000) {
          maxNum = parsed;
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error calculating next local order number: $e');
    }

    return (maxNum + 1).toString();
  }

  // --- Day Closings ---
  static final List<DayClosingModel> _webDayClosings = [];

  Future<void> saveDayClosing(DayClosingModel closing) async {
    if (kIsWeb) {
      _webDayClosings.removeWhere((c) => c.businessDate == closing.businessDate);
      _webDayClosings.insert(0, closing);
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.insert('day_closings', closing.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<DayClosingModel>> getDayClosings() async {
    if (kIsWeb) return List.from(_webDayClosings);
    final db = await database;
    if (db == null) return [];
    try {
      final List<Map<String, dynamic>> maps = await db.query('day_closings', orderBy: 'id DESC');
      return maps.map((m) => DayClosingModel.fromJson(m)).toList();
    } catch (e) {
      return [];
    }
  }
}

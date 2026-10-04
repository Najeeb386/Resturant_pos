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
    Database db = await openDatabase(
      path,
      version: 5,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    await _migrateOrdersTable(db);
    return db;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await _migrateOrdersTable(db);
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
    if (oldVersion < 4) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS staff(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            role TEXT,
            phone TEXT,
            shift TEXT,
            status TEXT
          )
        ''');
        List<Map<String, dynamic>> expCols = await db.rawQuery("PRAGMA table_info(expenses)");
        Set<String> expColNames = expCols.map((c) => c['name'].toString()).toSet();
        if (!expColNames.contains('title')) {
          await db.execute("ALTER TABLE expenses ADD COLUMN title TEXT");
        }
      } catch (e) {
        if (kDebugMode) print('Upgrade to v4 error: $e');
      }
    }
  }

  Future<void> _migrateOrdersTable(Database db) async {
    try {
      List<Map<String, dynamic>> columns = await db.rawQuery("PRAGMA table_info(orders)");
      Set<String> columnNames = columns.map((c) => c['name'].toString()).toSet();

      if (!columnNames.contains('order_number')) {
        await db.execute("ALTER TABLE orders ADD COLUMN order_number INTEGER");
      }
      if (!columnNames.contains('table_id')) {
        await db.execute("ALTER TABLE orders ADD COLUMN table_id INTEGER");
      }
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
      if (!columnNames.contains('synced')) {
        await db.execute("ALTER TABLE orders ADD COLUMN synced INTEGER DEFAULT 0");
      }
      if (!columnNames.contains('items_json')) {
        await db.execute("ALTER TABLE orders ADD COLUMN items_json TEXT");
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
        variants_json TEXT,
        deal_items_json TEXT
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
        order_number INTEGER,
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
        title TEXT,
        amount REAL,
        category TEXT,
        date TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE staff(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        role TEXT,
        phone TEXT,
        shift TEXT,
        status TEXT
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
      row['deal_items_json'] = jsonEncode(item.dealItems.map((d) => d.toJson()).toList());
      row.remove('variants');
      row.remove('deal_items');
      batch.insert('menu_items', row, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      try {
        await db.execute('ALTER TABLE menu_items ADD COLUMN deal_items_json TEXT');
      } catch (_) {}
      Batch retryBatch = db.batch();
      retryBatch.delete('menu_items');
      for (var item in items) {
        Map<String, dynamic> row = item.toJson();
        row['variants_json'] = jsonEncode(item.variants.map((v) => v.toJson()).toList());
        row['deal_items_json'] = jsonEncode(item.dealItems.map((d) => d.toJson()).toList());
        row.remove('variants');
        row.remove('deal_items');
        retryBatch.insert('menu_items', row, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      try {
        await retryBatch.commit(noResult: true);
      } catch (_) {}
    }
  }

  Future<List<MenuItem>> getMenuItems() async {
    if (kIsWeb) return List.from(_webMenuItems);
    final db = await database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query('menu_items');
    return maps.map((m) {
      Map<String, dynamic> mutableMap = Map<String, dynamic>.from(m);
      if (mutableMap['variants_json'] != null) {
        try {
          mutableMap['variants'] = jsonDecode(mutableMap['variants_json']);
        } catch (_) {}
      }
      if (mutableMap['deal_items_json'] != null) {
        try {
          mutableMap['deal_items'] = jsonDecode(mutableMap['deal_items_json']);
        } catch (_) {}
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
  Future<void> saveOrders(List<OrderModel> orders) async {
    if (orders.isEmpty) return;
    if (kIsWeb) {
      for (var order in orders) {
        _webOrders.removeWhere((o) => o.localId == order.localId);
        _webOrders.insert(0, order);
      }
      return;
    }
    final db = await database;
    if (db == null) return;

    Batch batch = db.batch();
    for (var order in orders) {
      Map<String, dynamic> row = order.toJson();
      row['items_json'] = jsonEncode(order.items.map((i) => i.toJson()).toList());
      row.remove('items');
      batch.insert('orders', row, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      await _migrateOrdersTable(db);
      Batch retryBatch = db.batch();
      for (var order in orders) {
        Map<String, dynamic> row = order.toJson();
        row['items_json'] = jsonEncode(order.items.map((i) => i.toJson()).toList());
        row.remove('items');
        retryBatch.insert('orders', row, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      try {
        await retryBatch.commit(noResult: true);
      } catch (err) {
        if (kDebugMode) print('saveOrders batch retry error: $err');
      }
    }
  }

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
  Future<void> saveInventoryItems(List<InventoryModel> items) async {
    if (kIsWeb) {
      _webInventory.clear();
      _webInventory.addAll(items);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('inventory');
    for (var item in items) {
      batch.insert('inventory', item.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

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

  Future<List<InventoryModel>> getInventory() async {
    if (kIsWeb) return List.from(_webInventory);
    final db = await database;
    if (db == null) return [];
    try {
      final List<Map<String, dynamic>> maps = await db.query('inventory');
      return maps.map((m) => InventoryModel.fromJson(m)).toList();
    } catch (e) {
      return [];
    }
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

  // --- Expenses ---
  static final List<ExpenseModel> _webExpenses = [];

  Future<void> saveExpenses(List<ExpenseModel> expenses) async {
    if (kIsWeb) {
      _webExpenses.clear();
      _webExpenses.addAll(expenses);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('expenses');
    for (var exp in expenses) {
      batch.insert('expenses', exp.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<int> saveExpense(ExpenseModel expense) async {
    if (kIsWeb) {
      int id = expense.id > 0 ? expense.id : DateTime.now().millisecondsSinceEpoch;
      ExpenseModel saved = ExpenseModel(
        id: id,
        title: expense.title,
        amount: expense.amount,
        category: expense.category,
        date: expense.date,
        notes: expense.notes,
      );
      int idx = _webExpenses.indexWhere((e) => e.id == id);
      if (idx > -1) {
        _webExpenses[idx] = saved;
      } else {
        _webExpenses.insert(0, saved);
      }
      return id;
    }
    final db = await database;
    if (db == null) return 0;
    Map<String, dynamic> row = expense.toJson();
    if (expense.id == 0) row.remove('id');
    return await db.insert('expenses', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ExpenseModel>> getExpenses() async {
    if (kIsWeb) return List.from(_webExpenses);
    final db = await database;
    if (db == null) return [];
    try {
      final List<Map<String, dynamic>> maps = await db.query('expenses', orderBy: 'id DESC');
      return maps.map((m) => ExpenseModel.fromJson(m)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteExpense(int id) async {
    if (kIsWeb) {
      _webExpenses.removeWhere((e) => e.id == id);
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // --- Staff ---
  static final List<StaffModel> _webStaff = [];

  Future<void> saveStaff(List<StaffModel> staff) async {
    if (kIsWeb) {
      _webStaff.clear();
      _webStaff.addAll(staff);
      return;
    }
    final db = await database;
    if (db == null) return;
    Batch batch = db.batch();
    batch.delete('staff');
    for (var s in staff) {
      batch.insert('staff', s.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<int> saveStaffMember(StaffModel member) async {
    if (kIsWeb) {
      int id = member.id > 0 ? member.id : DateTime.now().millisecondsSinceEpoch;
      StaffModel saved = StaffModel(
        id: id,
        name: member.name,
        role: member.role,
        phone: member.phone,
        shift: member.shift,
        status: member.status,
      );
      int idx = _webStaff.indexWhere((s) => s.id == id);
      if (idx > -1) {
        _webStaff[idx] = saved;
      } else {
        _webStaff.add(saved);
      }
      return id;
    }
    final db = await database;
    if (db == null) return 0;
    Map<String, dynamic> row = member.toJson();
    if (member.id == 0) row.remove('id');
    return await db.insert('staff', row, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<StaffModel>> getStaff() async {
    if (kIsWeb) return List.from(_webStaff);
    final db = await database;
    if (db == null) return [];
    try {
      final List<Map<String, dynamic>> maps = await db.query('staff');
      return maps.map((m) => StaffModel.fromJson(m)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteStaffMember(int id) async {
    if (kIsWeb) {
      _webStaff.removeWhere((s) => s.id == id);
      return;
    }
    final db = await database;
    if (db == null) return;
    await db.delete('staff', where: 'id = ?', whereArgs: [id]);
  }

  // --- Sequential Order Numbering ---
  Future<String> getNextLocalOrderNumber() async {
    int maxNum = 0;
    if (kIsWeb) {
      for (var o in _webOrders) {
        int? serverId = o.serverId;
        if (serverId != null && serverId > maxNum && serverId < 1000000) maxNum = serverId;
        String cleanId = o.localId.replaceAll(RegExp(r'[^0-9]'), '');
        int? parsed = int.tryParse(cleanId);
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

      final List<Map<String, dynamic>> localOrders = await db.query('orders', columns: ['local_id', 'server_id']);
      for (var row in localOrders) {
        if (row['server_id'] != null) {
          int? sId = int.tryParse(row['server_id'].toString());
          if (sId != null && sId > maxNum && sId < 1000000) maxNum = sId;
        }
        String lid = row['local_id']?.toString() ?? '';
        String cleanId = lid.replaceAll(RegExp(r'[^0-9]'), '');
        int? parsed = int.tryParse(cleanId);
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


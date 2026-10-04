import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/local_db_service.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';

class AppProvider extends ChangeNotifier {
  final LocalDbService _dbService = LocalDbService();
  final SyncService _syncService = SyncService();
  Timer? _pollingTimer;

  bool _isLoading = false;
  String? _errorMessage;

  List<MenuCategory> _categories = [];
  List<MenuItem> _menuItems = [];
  List<TableModel> _tables = [];
  List<OrderModel> _orders = [];
  List<InventoryModel> _inventory = [];
  List<ExpenseModel> _expenses = [];
  List<StaffModel> _staff = [];

  // Active POS state
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _orderType = 'takeaway'; // takeaway | dine_in | delivery
  int? _selectedTableId;
  String _customerName = '';
  String _customerPhone = '';
  String _deliveryAddress = '';
  double _deliveryFee = 0.0;
  double _extraCharges = 0.0;
  String _discountType = 'fixed'; // 'fixed' | 'percentage'
  double _discountValue = 0.0;
  String _riderName = '';
  String _paymentMethod = 'Cash';
  double _cashReceived = 0.0;
  int _cartResetVersion = 0;

  List<CartItem> _cart = [];
  List<OrderModel> _drafts = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  SyncStatus get syncStatus => _syncService.status;
  int get pendingSyncCount => _syncService.pendingCount;
  int get cartResetVersion => _cartResetVersion;

  List<MenuCategory> get categories => _categories;
  List<MenuItem> get menuItems => _menuItems;
  List<TableModel> get tables => _tables;
  List<OrderModel> get orders => _orders;
  List<InventoryModel> get inventory => _inventory;
  List<ExpenseModel> get expenses => _expenses;
  List<StaffModel> get staff => _staff;
  List<OrderModel> get drafts => _drafts;


  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get orderType => _orderType;
  int? get selectedTableId => _selectedTableId;
  String get customerName => _customerName;
  String get customerPhone => _customerPhone;
  String get deliveryAddress => _deliveryAddress;
  double get deliveryFee => _deliveryFee;
  String get paymentMethod => _paymentMethod;
  double get cashReceived => _cashReceived;

  void setCashReceived(double val) {
    _cashReceived = val;
    notifyListeners();
  }

  List<CartItem> get cart => _cart;

  // Restaurant Profile & Financial Settings
  String _restaurantLogo = '';
  String _restaurantName = 'Sandwich Ship';
  String _restaurantPhone = '03262245045';
  String _restaurantEmail = 'sandwichship@gmail.com';
  String _gstTaxNumber = '';
  String _completeAddress = 'N/A';
  String _currencyCode = 'PKR';
  String _currencySymbol = 'Rs';
  double _taxPercentage = 0.0;
  String _themeColor = '#f97316';
  List<String> _availablePaymentMethods = ['Cash', 'Card', 'COD', 'EasyPaisa', 'JazzCash', 'Online'];
  bool _bypassKitchen = false;
  String _receiptHeaderMessage = 'Welcome to our Restaurant!';
  String _receiptFooterMessage = 'Thank you for dining with us!';
  String _openingTime = '11:00';
  String _closingTime = '04:00';
  double _openingCash = 0.0;
  List<DayClosingModel> _dayClosings = [];
  Map<String, dynamic>? _kotSettings;

  // Getters for Restaurant Settings
  String get restaurantLogo => _restaurantLogo;
  String get restaurantName => _restaurantName;
  String get restaurantPhone => _restaurantPhone;
  String get restaurantEmail => _restaurantEmail;
  String get gstTaxNumber => _gstTaxNumber;
  String get completeAddress => _completeAddress;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  double get taxPercentage => _taxPercentage;
  String get themeColor => _themeColor;
  List<String> get availablePaymentMethods => _availablePaymentMethods;
  bool get bypassKitchen => _bypassKitchen;
  String get receiptHeaderMessage => _receiptHeaderMessage;
  String get receiptFooterMessage => _receiptFooterMessage;
  String get openingTime => _openingTime;
  String get closingTime => _closingTime;
  double get openingCash => _openingCash;
  List<DayClosingModel> get dayClosings => _dayClosings;
  Map<String, dynamic>? get kotSettings => _kotSettings;

  double get subtotal => _cart.fold(0, (sum, i) => sum + (i.price * i.qty));
  double get tax => subtotal * (_taxPercentage / 100.0);
  double get extraCharges => _extraCharges;
  String get discountType => _discountType;
  double get discountValue => _discountValue;
  String get riderName => _riderName;

  double get discountAmount => _discountType == 'percentage'
      ? (subtotal * _discountValue) / 100.0
      : _discountValue;

  double get total => (subtotal + tax + (_orderType == 'delivery' ? _deliveryFee : 0) + _extraCharges - discountAmount).clamp(0.0, double.infinity);

  DateTime getBusinessDate({DateTime? timestamp, String? dateStr}) {
    DateTime time;
    if (timestamp != null) {
      time = timestamp.toLocal();
    } else if (dateStr != null && dateStr.trim().isNotEmpty) {
      try {
        String formatted = dateStr.trim();
        if (!formatted.contains('T') && formatted.contains(' ')) {
          formatted = formatted.replaceFirst(' ', 'T');
        }
        if (!formatted.endsWith('Z') && !RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(formatted)) {
          formatted = '${formatted}Z';
        }
        time = DateTime.parse(formatted).toLocal();
      } catch (_) {
        time = DateTime.now();
      }
    } else {
      time = DateTime.now();
    }

    int openH = 11;
    int openM = 0;

    int? parseHour(String str) {
      String trimmed = str.trim().toUpperCase();
      if (trimmed.isEmpty) return null;
      bool isPm = trimmed.contains('PM');
      bool isAm = trimmed.contains('AM');
      String clean = trimmed.replaceAll('AM', '').replaceAll('PM', '').trim();
      List<String> parts = clean.split(':');
      if (parts.isNotEmpty) {
        int? h = int.tryParse(parts[0]);
        if (h != null) {
          if (isPm && h < 12) h += 12;
          if (isAm && h == 12) h = 0;
          return h;
        }
      }
      return null;
    }

    int parseMin(String str) {
      String clean = str.trim().toUpperCase().replaceAll('AM', '').replaceAll('PM', '').trim();
      List<String> parts = clean.split(':');
      if (parts.length > 1) {
        return int.tryParse(parts[1]) ?? 0;
      }
      return 0;
    }

    openH = parseHour(_openingTime) ?? 11;
    openM = parseMin(_openingTime);

    if (time.hour < openH || (time.hour == openH && time.minute < openM)) {
      return DateTime(time.year, time.month, time.day).subtract(const Duration(days: 1));
    }
    return DateTime(time.year, time.month, time.day);
  }

  Future<void> updateRestaurantSettings({
    String? logo,
    String? name,
    String? phone,
    String? email,
    String? gst,
    String? address,
    String? currencyCode,
    String? currencySymbol,
    double? taxPercentage,
    String? themeColor,
    List<String>? paymentMethods,
    bool? bypassKitchen,
    String? headerMsg,
    String? footerMsg,
    String? openingTime,
    String? closingTime,
    double? openingCash,
    Map<String, dynamic>? kotSettings,
  }) async {
    if (logo != null) _restaurantLogo = logo;
    if (name != null) _restaurantName = name;
    if (phone != null) _restaurantPhone = phone;
    if (email != null) _restaurantEmail = email;
    if (gst != null) _gstTaxNumber = gst;
    if (address != null) _completeAddress = address;
    if (currencyCode != null) _currencyCode = currencyCode;
    if (currencySymbol != null) _currencySymbol = currencySymbol;
    if (taxPercentage != null) _taxPercentage = taxPercentage;
    if (themeColor != null) _themeColor = themeColor;
    if (paymentMethods != null) _availablePaymentMethods = paymentMethods;
    if (bypassKitchen != null) _bypassKitchen = bypassKitchen;
    if (headerMsg != null) _receiptHeaderMessage = headerMsg;
    if (footerMsg != null) _receiptFooterMessage = footerMsg;
    if (openingTime != null) _openingTime = openingTime;
    if (closingTime != null) _closingTime = closingTime;
    if (openingCash != null) _openingCash = openingCash;
    if (kotSettings != null) _kotSettings = kotSettings;
    await _saveStateToPrefs();
    notifyListeners();

    await ApiService.updateRestaurantSettings(
      name: name,
      phone: phone,
      email: email,
      gstNumber: gst,
      address: address,
      currency: currencyCode,
      currencySymbol: currencySymbol,
      taxPercentage: taxPercentage,
      primaryColor: themeColor,
      paymentMethods: paymentMethods,
      bypassKitchen: bypassKitchen,
      receiptHeader: headerMsg,
      receiptFooter: footerMsg,
      openingTime: openingTime,
      closingTime: closingTime,
      openingCash: openingCash,
      kotSettings: kotSettings ?? _kotSettings,
    );
  }

  void addPaymentMethod(String method) {
    if (method.trim().isNotEmpty && !_availablePaymentMethods.contains(method.trim())) {
      _availablePaymentMethods.add(method.trim());
      notifyListeners();
    }
  }

  Future<void> addCategory(String name) async {
    int newId = DateTime.now().millisecondsSinceEpoch;
    MenuCategory cat = MenuCategory(id: newId, name: name);
    _categories.add(cat);
    await _dbService.saveCategories(_categories);
    notifyListeners();

    try {
      var res = await ApiService.saveCategory(name: name);
      if (res != null && res['category'] != null) {
        MenuCategory serverCat = MenuCategory.fromJson(res['category']);
        int idx = _categories.indexWhere((c) => c.id == newId);
        if (idx > -1) {
          _categories[idx] = serverCat;
          await _dbService.saveCategories(_categories);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) print('API save category error: $e');
    }
  }

  Future<void> updateCategory(int id, String name) async {
    int idx = _categories.indexWhere((c) => c.id == id);
    if (idx > -1) {
      _categories[idx] = MenuCategory(id: id, name: name);
      await _dbService.saveCategories(_categories);
      notifyListeners();
      await ApiService.saveCategory(id: id, name: name);
    }
  }

  Future<void> deleteCategory(int id) async {
    _categories.removeWhere((c) => c.id == id);
    await _dbService.saveCategories(_categories);
    notifyListeners();
    await ApiService.deleteCategory(id);
  }

  Future<void> addMenuItem(MenuItem item) async {
    _menuItems.add(item);
    await _dbService.saveMenuItems(_menuItems);
    notifyListeners();

    try {
      var res = await ApiService.saveMenuItem(
        name: item.name,
        categoryId: item.categoryId,
        price: item.price,
        costPrice: item.costPrice,
        stockQuantity: item.stockQuantity,
        description: item.description,
        imageUrl: item.image,
        isDeal: item.isDeal,
        variants: item.variants,
        dealItems: item.dealItems,
      );
      if (res != null && res['item'] != null) {
        MenuItem serverItem = MenuItem.fromJson(res['item']);
        int idx = _menuItems.indexWhere((m) => m.id == item.id);
        if (idx > -1) {
          _menuItems[idx] = serverItem;
          await _dbService.saveMenuItems(_menuItems);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) print('API save menu item error: $e');
    }
  }

  Future<void> updateMenuItem(MenuItem item) async {
    int idx = _menuItems.indexWhere((m) => m.id == item.id);
    if (idx > -1) {
      _menuItems[idx] = item;
      await _dbService.saveMenuItems(_menuItems);
      notifyListeners();
      await ApiService.saveMenuItem(
        id: item.id,
        name: item.name,
        categoryId: item.categoryId,
        price: item.price,
        costPrice: item.costPrice,
        stockQuantity: item.stockQuantity,
        description: item.description,
        imageUrl: item.image,
        isDeal: item.isDeal,
        variants: item.variants,
        dealItems: item.dealItems,
      );
    }
  }

  Future<void> deleteMenuItem(int id) async {
    _menuItems.removeWhere((m) => m.id == id);
    await _dbService.saveMenuItems(_menuItems);
    notifyListeners();
    await ApiService.deleteMenuItem(id);
  }

  // Subscription, 7-Day Offline Lockout & Version Check State
  DateTime? _lastOnlineSyncDate;
  String _subscriptionStatus = 'active';
  bool _isSuperAdmin = false;
  List<String> _allowedFeatures = ['pos_billing', 'tables', 'kitchen', 'orders', 'menu', 'inventory', 'expenses', 'reports', 'staff', '3d_studio', 'ai_3d_scanner'];

  String _currentAppVersion = '1.0.0';
  String _latestAppVersion = '1.0.0';
  String _appDownloadUrl = '';
  String _appReleaseNotes = '';

  DateTime? get lastOnlineSyncDate => _lastOnlineSyncDate;
  String get subscriptionStatus => _subscriptionStatus;
  bool get isSuperAdmin => _isSuperAdmin;
  List<String> get allowedFeatures => _allowedFeatures;

  String get currentAppVersion => _currentAppVersion;
  String get latestAppVersion => _latestAppVersion;
  String get appDownloadUrl => _appDownloadUrl;
  String get appReleaseNotes => _appReleaseNotes;

  bool get isAppUpdateAvailable {
    if (_latestAppVersion.trim().isEmpty) return false;
    return _latestAppVersion.trim() != _currentAppVersion.trim();
  }

  int get offlineDaysCount {
    if (_lastOnlineSyncDate == null) return 0;
    return DateTime.now().difference(_lastOnlineSyncDate!).inDays;
  }

  bool get isOfflineLocked => offlineDaysCount >= 7;

  bool get isSubscriptionLocked {
    if (_isSuperAdmin) return false;
    String st = _subscriptionStatus.trim().toLowerCase();
    if (st.isEmpty) return false;

    const lockedStatuses = {
      'canceled',
      'cancelled',
      'expired',
      'inactive',
      'disabled',
      'suspended',
      'unpaid',
      'terminated',
      'deactivated',
      'past_due',
      'false',
      '0',
    };

    if (lockedStatuses.contains(st)) {
      return true;
    }

    const activeStatuses = {'active', 'trialing', 'paid', 'ok', '1', 'true'};
    return !activeStatuses.contains(st);
  }

  bool isFeatureAllowed(String feature) {
    if (_isSuperAdmin) return true;
    if (feature == 'dashboard' || feature == 'settings') return true;
    if (_allowedFeatures.isEmpty) return true;

    String searchKey = feature.toLowerCase();
    return _allowedFeatures.any((f) {
      String featLower = f.toLowerCase();
      if (featLower == searchKey) return true;
      if (searchKey == '3d_studio' && (featLower.contains('3d') || featLower.contains('ai_3d_scanner'))) return true;
      if (searchKey == 'pos_billing' && featLower.contains('pos')) return true;
      if (searchKey == 'tables' && featLower.contains('table')) return true;
      if (searchKey == 'kitchen' && featLower.contains('kitchen')) return true;
      if (searchKey == 'orders' && featLower.contains('order')) return true;
      if (searchKey == 'menu' && featLower.contains('menu')) return true;
      if (searchKey == 'inventory' && featLower.contains('inventory')) return true;
      if (searchKey == 'expenses' && featLower.contains('expense')) return true;
      if (searchKey == 'reports' && (featLower.contains('report') || featLower.contains('analytics'))) return true;
      if ((searchKey == 'qr' || searchKey == 'qr_code' || searchKey == 'qr_ordering') &&
          (featLower.contains('qr') || featLower.contains('qr_code') || featLower.contains('qr_ordering'))) return true;
      return false;
    });
  }

  Future<void> _loadStateFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String? syncStr = prefs.getString('last_online_sync_date');
    if (syncStr != null) {
      _lastOnlineSyncDate = DateTime.tryParse(syncStr);
    } else {
      _lastOnlineSyncDate = DateTime.now();
      await prefs.setString('last_online_sync_date', _lastOnlineSyncDate!.toIso8601String());
    }

    _subscriptionStatus = prefs.getString('subscription_status') ?? 'active';
    _isSuperAdmin = prefs.getBool('is_super_admin') ?? false;
    List<String>? savedFeatures = prefs.getStringList('allowed_features');
    if (savedFeatures != null && savedFeatures.isNotEmpty) {
      _allowedFeatures = savedFeatures;
    }

    String? savedKotStr = prefs.getString('kot_settings');
    if (savedKotStr != null && savedKotStr.isNotEmpty) {
      try {
        _kotSettings = jsonDecode(savedKotStr);
      } catch (_) {}
    }
  }

  Future<void> _saveStateToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_lastOnlineSyncDate != null) {
      await prefs.setString('last_online_sync_date', _lastOnlineSyncDate!.toIso8601String());
    }
    await prefs.setString('subscription_status', _subscriptionStatus);
    await prefs.setBool('is_super_admin', _isSuperAdmin);
    await prefs.setStringList('allowed_features', _allowedFeatures);
    if (_kotSettings != null) {
      await prefs.setString('kot_settings', jsonEncode(_kotSettings));
    }
  }

  AppProvider() {
    _syncService.initNetworkListener(() {
      notifyListeners();
    });
    loadLocalData();
    _startSilentPolling();
  }

  void _startSilentPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      refreshFromApi(silent: true);
    });
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  // --- Inventory Management ---
  Future<void> addInventoryItem({
    required String name,
    required String unit,
    required double quantity,
    required double minQuantity,
    String? expiryDate,
  }) async {
    int newId = DateTime.now().millisecondsSinceEpoch;
    InventoryModel item = InventoryModel(
      id: newId,
      name: name,
      unit: unit,
      quantity: quantity,
      minQuantity: minQuantity,
      expiryDate: expiryDate,
    );

    _inventory.add(item);
    await _dbService.saveInventoryItem(item);
    notifyListeners();

    try {
      var res = await ApiService.saveInventoryItem(
        name: name,
        unit: unit,
        quantity: quantity,
        minQuantity: minQuantity,
        expiryDate: expiryDate,
      );
      if (res != null && res['inventory'] != null) {
        InventoryModel serverItem = InventoryModel.fromJson(res['inventory']);
        int idx = _inventory.indexWhere((i) => i.id == newId);
        if (idx > -1) {
          _inventory[idx] = serverItem;
          await _dbService.saveInventoryItem(serverItem);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) print('API save inventory item error: $e');
    }
  }

  Future<void> updateInventoryItem(
    int id, {
    required String name,
    required String unit,
    required double quantity,
    required double minQuantity,
    String? expiryDate,
  }) async {
    int idx = _inventory.indexWhere((i) => i.id == id);
    if (idx > -1) {
      InventoryModel updated = InventoryModel(
        id: id,
        name: name,
        unit: unit,
        quantity: quantity,
        minQuantity: minQuantity,
        expiryDate: expiryDate,
      );
      _inventory[idx] = updated;
      await _dbService.saveInventoryItem(updated);
      notifyListeners();

      await ApiService.saveInventoryItem(
        id: id,
        name: name,
        unit: unit,
        quantity: quantity,
        minQuantity: minQuantity,
        expiryDate: expiryDate,
      );
    }
  }

  Future<void> deleteInventoryItem(int id) async {
    _inventory.removeWhere((i) => i.id == id);
    await _dbService.deleteInventoryItem(id);
    notifyListeners();
    await ApiService.deleteInventoryItem(id);
  }


  void setSelectedCategory(String cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void setOrderType(String type) {
    _orderType = type;
    if (type != 'dine_in') _selectedTableId = null;
    notifyListeners();
  }

  void setSelectedTableId(int? id) {
    _selectedTableId = id;
    if (id != null) {
      try {
        OrderModel existing = _drafts.firstWhere(
          (d) => d.tableId == id && d.status.toLowerCase() != 'completed' && d.status.toLowerCase() != 'cancelled'
        );
        loadDraft(existing);
        return;
      } catch (_) {}
    }
    notifyListeners();
  }

  void setCustomerInfo({String? name, String? phone, String? address, double? fee}) {
    if (name != null) _customerName = name;
    if (phone != null) _customerPhone = phone;
    if (address != null) _deliveryAddress = address;
    if (fee != null) _deliveryFee = fee;
    notifyListeners();
  }

  void setExtraCharges(double fee) {
    _extraCharges = fee;
    notifyListeners();
  }

  void setDiscount(String type, double val) {
    _discountType = type;
    _discountValue = val;
    notifyListeners();
  }

  void setRiderName(String rider) {
    _riderName = rider;
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  // --- Cart Actions ---
  bool addToCart(MenuItem item) {
    if (item.stockQuantity <= 0) return false;

    int existingIndex = _cart.indexWhere((c) => c.menuItemId == item.id && c.variantId == null);
    int currentQty = existingIndex > -1 ? _cart[existingIndex].qty : 0;
    
    if ((currentQty + 1) > item.stockQuantity) {
      return false; // Stock limit reached
    }

    if (existingIndex > -1) {
      _cart[existingIndex].qty += 1;
    } else {
      _cart.add(CartItem(
        menuItemId: item.id,
        cartKey: '${item.id}',
        name: item.name,
        price: item.price,
        qty: 1,
      ));
    }
    notifyListeners();
    return true;
  }

  bool addVariantToCart(MenuItem item, MenuItemVariant variant) {
    if (item.stockQuantity <= 0) return false;

    String cartKey = '${item.id}-${variant.id}';
    String name = '${item.name} (${variant.name})';

    int existingIndex = _cart.indexWhere((c) => c.cartKey == cartKey);
    int currentQty = existingIndex > -1 ? _cart[existingIndex].qty : 0;

    if ((currentQty + 1) > item.stockQuantity) {
      return false; // Stock limit reached
    }

    if (existingIndex > -1) {
      _cart[existingIndex].qty += 1;
    } else {
      _cart.add(CartItem(
        menuItemId: item.id,
        variantId: variant.id,
        variantName: variant.name,
        cartKey: cartKey,
        name: name,
        price: variant.price,
        qty: 1,
      ));
    }
    notifyListeners();
    return true;
  }

  bool updateCartQty(String cartKey, int delta) {
    int index = _cart.indexWhere((c) => c.cartKey == cartKey);
    if (index > -1) {
      int currentQty = _cart[index].qty;
      int newQty = currentQty + delta;

      if (delta > 0) {
        MenuItem? menuItem;
        try {
          menuItem = _menuItems.firstWhere((m) => m.id == _cart[index].menuItemId);
        } catch (_) {
          menuItem = null;
        }

        if (menuItem != null && newQty > menuItem.stockQuantity) {
          return false; // Stock limit reached
        }
      }

      if (newQty <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index].qty = newQty;
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void clearCart() {
    _cart.clear();
    _customerName = '';
    _customerPhone = '';
    _deliveryAddress = '';
    _deliveryFee = 0.0;
    _extraCharges = 0.0;
    _discountType = 'fixed';
    _discountValue = 0.0;
    _riderName = '';
    _paymentMethod = 'Cash';
    _selectedTableId = null;
    _cashReceived = 0.0;
    _cartResetVersion++;
    notifyListeners();
  }

  // --- Load Data Offline & Sync ---
  List<OrderModel> _deduplicateOrders(List<OrderModel> list) {
    Map<String, OrderModel> mapByServerId = {};
    Map<String, OrderModel> mapByLocalId = {};
    List<OrderModel> result = [];

    for (var o in list) {
      String? localKey = o.localId.isNotEmpty ? o.localId : null;
      String? serverKey = o.serverId != null ? o.serverId.toString() : null;

      OrderModel? existing;
      if (serverKey != null && mapByServerId.containsKey(serverKey)) {
        existing = mapByServerId[serverKey];
      } else if (localKey != null && mapByLocalId.containsKey(localKey)) {
        existing = mapByLocalId[localKey];
      }

      if (existing == null) {
        if (serverKey != null) mapByServerId[serverKey] = o;
        if (localKey != null) mapByLocalId[localKey] = o;
        result.add(o);
      } else {
        bool oIsBetter = (o.serverId != null && existing.serverId == null) ||
                         (o.synced && !existing.synced);
        if (oIsBetter) {
          int index = result.indexOf(existing);
          if (index != -1) {
            result[index] = o;
          }
          if (serverKey != null) mapByServerId[serverKey] = o;
          if (localKey != null) mapByLocalId[localKey] = o;
          if (existing.serverId != null) mapByServerId[existing.serverId.toString()] = o;
          if (existing.localId.isNotEmpty) mapByLocalId[existing.localId] = o;
        }
      }
    }
    return result;
  }

  Future<void> loadLocalData() async {
    await _loadStateFromPrefs();
    _categories = await _dbService.getCategories();
    _menuItems = await _dbService.getMenuItems();
    _tables = await _dbService.getTables();
    List<OrderModel> rawOrders = await _dbService.getOrders();
    _orders = _deduplicateOrders(rawOrders);
    _inventory = await _dbService.getInventory();
    _expenses = await _dbService.getExpenses();
    _staff = await _dbService.getStaff();
    _dayClosings = await _dbService.getDayClosings();

    // Populate persistent draft bills strictly for active non-completed orders & open table bills
    _drafts = _orders.where((o) {
      String st = o.status.toLowerCase();
      String ps = o.paymentStatus.toLowerCase();
      bool isNotClosed = st != 'completed' && st != 'cancelled';
      bool isDraftOrTable = ps == 'unpaid' || o.tableId != null || st == 'pending' || st == 'draft';
      return isNotClosed && isDraftOrTable;
    }).toList();
    _drafts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    await _syncService.updatePendingCount();
    notifyListeners();
  }

  // --- Expenses Management ---
  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    required String date,
    String? notes,
  }) async {
    ExpenseModel exp = ExpenseModel(
      id: 0,
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
    );
    int savedId = await _dbService.saveExpense(exp);
    ExpenseModel saved = ExpenseModel(
      id: savedId,
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
    );
    _expenses.insert(0, saved);
    notifyListeners();

    try {
      var res = await ApiService.saveExpense(
        amount: amount,
        category: category,
        date: date,
        notes: notes,
        title: title,
      );
      if (res != null && res['expense'] != null) {
        ExpenseModel serverExp = ExpenseModel.fromJson(res['expense']);
        int idx = _expenses.indexWhere((e) => e.id == savedId || e.id == 0);
        if (idx > -1) {
          _expenses[idx] = serverExp;
          await _dbService.saveExpense(serverExp);
          notifyListeners();
        }
      }
    } catch (e) {
      if (kDebugMode) print('API save expense error: $e');
    }
  }

  Future<void> deleteExpense(int id) async {
    _expenses.removeWhere((e) => e.id == id);
    await _dbService.deleteExpense(id);
    notifyListeners();
    await ApiService.deleteExpense(id);
  }


  // --- Staff Management ---
  Future<void> addStaffMember({
    required String name,
    required String role,
    required String phone,
    String shift = 'Morning',
    String status = 'Active',
  }) async {
    StaffModel member = StaffModel(
      id: 0,
      name: name,
      role: role,
      phone: phone,
      shift: shift,
      status: status,
    );
    int savedId = await _dbService.saveStaffMember(member);
    StaffModel saved = StaffModel(
      id: savedId,
      name: name,
      role: role,
      phone: phone,
      shift: shift,
      status: status,
    );
    _staff.add(saved);
    notifyListeners();
  }

  Future<void> updateStaffStatus(int id, String status) async {
    int idx = _staff.indexWhere((s) => s.id == id);
    if (idx > -1) {
      StaffModel old = _staff[idx];
      StaffModel updated = StaffModel(
        id: old.id,
        name: old.name,
        role: old.role,
        phone: old.phone,
        shift: old.shift,
        status: status,
      );
      _staff[idx] = updated;
      await _dbService.saveStaffMember(updated);
      notifyListeners();
    }
  }

  Future<void> deleteStaffMember(int id) async {
    _staff.removeWhere((s) => s.id == id);
    await _dbService.deleteStaffMember(id);
    notifyListeners();
  }

  Future<void> refreshFromApi({bool silent = false}) async {
    if (!await ApiService.isLoggedIn()) {
      if (!silent) {
        _isLoading = false;
        await loadLocalData();
        notifyListeners();
      }
      return;
    }

    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      var data = await ApiService.fetchBootstrapData();

      if (data['restaurant'] != null) {
        var rest = data['restaurant'];
        _restaurantLogo = rest['logo'] ?? _restaurantLogo;
        _restaurantName = rest['name'] ?? _restaurantName;
        _restaurantPhone = rest['phone'] ?? _restaurantPhone;
        _restaurantEmail = rest['email'] ?? _restaurantEmail;
        _gstTaxNumber = rest['gst_number'] ?? _gstTaxNumber;
        _completeAddress = rest['address'] ?? _completeAddress;
        _currencyCode = rest['currency'] ?? _currencyCode;
        _currencySymbol = rest['currency_symbol'] ?? _currencySymbol;
        _taxPercentage = double.tryParse(rest['tax_percentage']?.toString() ?? '0') ?? _taxPercentage;
        _themeColor = rest['primary_color'] ?? _themeColor;
        _bypassKitchen = rest['kitchen_bypass'] == 1 || rest['kitchen_bypass'] == true;
        _receiptHeaderMessage = rest['receipt_header'] ?? _receiptHeaderMessage;
        _receiptFooterMessage = rest['receipt_footer'] ?? _receiptFooterMessage;
        _openingTime = rest['opening_time'] ?? _openingTime;
        _closingTime = rest['closing_time'] ?? _closingTime;
        _openingCash = double.tryParse(rest['opening_cash']?.toString() ?? '0') ?? _openingCash;
        if (rest['kot_settings'] != null) {
          if (rest['kot_settings'] is Map) {
            _kotSettings = Map<String, dynamic>.from(rest['kot_settings']);
          } else if (rest['kot_settings'] is String) {
            try {
              _kotSettings = jsonDecode(rest['kot_settings']);
            } catch (_) {}
          }
        }
      }

      dynamic subData = data['tenant_subscription'] ?? data['subscription'];
      if (subData != null) {
        if (subData is Map) {
          _subscriptionStatus = subData['status']?.toString() ?? _subscriptionStatus;
          _isSuperAdmin = subData['isSuperAdmin'] == true || subData['is_super_admin'] == true;
          if (subData['features'] != null && subData['features'] is List) {
            _allowedFeatures = List<String>.from(subData['features']);
          }
        } else if (subData is String) {
          _subscriptionStatus = subData;
        }
      } else if (data['subscription_status'] != null) {
        _subscriptionStatus = data['subscription_status'].toString();
      } else if (data['restaurant'] != null && data['restaurant']['subscription_status'] != null) {
        _subscriptionStatus = data['restaurant']['subscription_status'].toString();
      } else if (data['status'] != null && (data['status'] == 'canceled' || data['status'] == 'cancelled' || data['status'] == 'expired' || data['status'] == 'inactive')) {
        _subscriptionStatus = data['status'].toString();
      }

      if (data['app_version'] != null) {
        var ver = data['app_version'];
        _latestAppVersion = ver['latest_version'] ?? _latestAppVersion;
        _appDownloadUrl = ver['download_url'] ?? _appDownloadUrl;
        _appReleaseNotes = ver['release_notes'] ?? _appReleaseNotes;
      }

      _lastOnlineSyncDate = DateTime.now();
      await _saveStateToPrefs();

      if (data['categories'] != null) {
        _categories = (data['categories'] as List).map((c) => MenuCategory.fromJson(c)).toList();
        await _dbService.saveCategories(_categories);
      }
      if (data['menu_items'] != null) {
        _menuItems = (data['menu_items'] as List).map((i) => MenuItem.fromJson(i)).toList();
        await _dbService.saveMenuItems(_menuItems);
      }
      if (data['tables'] != null) {
        _tables = (data['tables'] as List).map((t) => TableModel.fromJson(t)).toList();
        await _dbService.saveTables(_tables);
      }
      if (data['inventory'] != null) {
        List<InventoryModel> apiInv = (data['inventory'] as List).map((i) => InventoryModel.fromJson(i)).toList();
        Map<int, InventoryModel> mergedMap = {};
        for (var item in apiInv) {
          mergedMap[item.id] = item;
        }
        for (var item in _inventory) {
          if (!mergedMap.containsKey(item.id)) {
            mergedMap[item.id] = item;
          }
        }
        _inventory = mergedMap.values.toList();
        await _dbService.saveInventoryItems(_inventory);
      }
      if (data['expenses'] != null) {
        List<ExpenseModel> apiExp = (data['expenses'] as List).map((e) => ExpenseModel.fromJson(e)).toList();
        Map<int, ExpenseModel> mergedMap = {};
        for (var item in apiExp) {
          mergedMap[item.id] = item;
        }
        for (var item in _expenses) {
          if (!mergedMap.containsKey(item.id)) {
            mergedMap[item.id] = item;
          }
        }
        _expenses = mergedMap.values.toList();
        await _dbService.saveExpenses(_expenses);
      }
      if (data['staff'] != null) {
        List<StaffModel> apiStaff = (data['staff'] as List).map((s) => StaffModel.fromJson(s)).toList();
        Map<int, StaffModel> mergedMap = {};
        for (var item in apiStaff) {
          mergedMap[item.id] = item;
        }
        for (var item in _staff) {
          if (!mergedMap.containsKey(item.id)) {
            mergedMap[item.id] = item;
          }
        }
        _staff = mergedMap.values.toList();
        await _dbService.saveStaff(_staff);
      }

      if (data['orders'] != null) {
        List<OrderModel> apiOrders = (data['orders'] as List).map((o) => OrderModel.fromJson(o)).toList();
        _orders = _deduplicateOrders([...apiOrders, ..._orders]);
        await _dbService.saveOrders(_orders);
        _drafts = _orders.where((o) {
          String st = o.status.toLowerCase();
          String ps = o.paymentStatus.toLowerCase();
          bool isNotClosed = st != 'completed' && st != 'cancelled';
          bool isDraftOrTable = ps == 'unpaid' || o.tableId != null || st == 'pending' || st == 'draft';
          return isNotClosed && isDraftOrTable;
        }).toList();
        _drafts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      _dayClosings = await _dbService.getDayClosings();
    } catch (e) {
      if (e.toString().contains('SUBSCRIPTION_LOCKED') || e.toString().contains('402') || e.toString().contains('403')) {
        _subscriptionStatus = 'canceled';
        await _saveStateToPrefs();
      } else if (!silent) {
        _errorMessage = 'Offline mode active. Loaded cached data.';
        await loadLocalData();
      }
    } finally {
      if (!silent) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  int _currentNavIndex = 1; // Default to POS Billing

  int get currentNavIndex => _currentNavIndex;

  void setNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }

  void updateTableStatusLocal(int tableId, String status) {
    int idx = _tables.indexWhere((t) => t.id == tableId);
    if (idx > -1) {
      _tables[idx] = TableModel(
        id: _tables[idx].id,
        tableNumber: _tables[idx].tableNumber,
        capacity: _tables[idx].capacity,
        status: status,
      );
      _dbService.saveTables(_tables);
      ApiService.updateTable(tableId, status: status);
      notifyListeners();
    }
  }

  String? _editingDraftLocalId;

  Future<String> getNextOrderNumber() async {
    int maxNum = 0;
    for (var o in _orders) {
      if (o.orderNumber != null && o.orderNumber! > maxNum) {
        maxNum = o.orderNumber!;
      } else if (o.orderNumber == null) {
        String cleanId = o.localId.replaceAll(RegExp(r'[^0-9]'), '');
        int? parsed = int.tryParse(cleanId);
        if (parsed != null && parsed > maxNum && parsed < 1000) {
          maxNum = parsed;
        }
      }
    }
    return (maxNum + 1).toString();
  }

  // --- Draft Bills Actions ---
  Future<OrderModel> saveAsDraft() async {
    if (_cart.isEmpty) throw Exception('Cart is empty');

    int? tableIdToMarkOccupied = _selectedTableId;
    OrderModel? existingOrder;
    if (_selectedTableId != null) {
      try {
        existingOrder = _orders.firstWhere((o) => o.tableId == _selectedTableId && o.status.toLowerCase() != 'completed' && o.status.toLowerCase() != 'cancelled');
      } catch (_) {
        existingOrder = null;
      }
    }

    if (existingOrder == null && _editingDraftLocalId != null) {
      try {
        existingOrder = _orders.firstWhere((o) => o.localId == _editingDraftLocalId);
      } catch (_) {
        existingOrder = null;
      }
    }

    String tableLabel = 'Table $_selectedTableId';
    if (_selectedTableId != null) {
      try {
        TableModel t = _tables.firstWhere((tbl) => tbl.id == _selectedTableId);
        String cleanNum = t.tableNumber.replaceAll(RegExp(r'^table\s*', caseSensitive: false), '');
        tableLabel = 'Table $cleanNum';
      } catch (_) {}
    }

    String localId = existingOrder?.localId ?? _editingDraftLocalId ?? await getNextOrderNumber();
    int? existingServerId = existingOrder?.serverId;
    bool isExisting = existingOrder != null;

    OrderModel draft = OrderModel(
      localId: localId,
      serverId: existingServerId,
      orderNumber: existingOrder?.orderNumber ?? int.tryParse(localId),
      tableId: _selectedTableId,
      orderType: _orderType,
      customerName: _customerName.isNotEmpty 
          ? _customerName 
          : (_selectedTableId != null ? '$tableLabel (Dine-In)' : 'Walk-in (Draft)'),
      customerPhone: _customerPhone,
      deliveryAddress: _deliveryAddress,
      riderName: _riderName,
      subtotal: subtotal,
      tax: tax,
      deliveryFee: _deliveryFee,
      extraCharges: _extraCharges,
      discountType: _discountType,
      discountAmount: discountAmount,
      total: total,
      paymentMethod: _paymentMethod,
      paymentStatus: 'unpaid',
      status: 'pending', // Marked pending so KDS picks up the active running ticket!
      isUpdated: isExisting,
      synced: false,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      items: List.from(_cart),
    );

    int existingDraftIndex = _drafts.indexWhere((d) => d.localId == localId);
    if (existingDraftIndex > -1) {
      _drafts[existingDraftIndex] = draft;
    } else {
      _drafts.insert(0, draft);
    }

    int existingOrderIndex = _orders.indexWhere((o) => o.localId == localId);
    if (existingOrderIndex > -1) {
      _orders[existingOrderIndex] = draft;
    } else {
      _orders.insert(0, draft);
    }

    await _dbService.saveOrder(draft);
    if (tableIdToMarkOccupied != null) {
      updateTableStatusLocal(tableIdToMarkOccupied, 'occupied');
    }
    _editingDraftLocalId = null;
    clearCart();

    _syncService.autoSyncPendingOrders().then((_) {
      loadLocalData();
    });

    notifyListeners();
    return draft;
  }

  void loadDraft(OrderModel draft) {
    _editingDraftLocalId = draft.localId;
    _cart = List.from(draft.items);
    _orderType = draft.orderType;
    _selectedTableId = draft.tableId;
    _customerName = draft.customerName;
    _customerPhone = draft.customerPhone ?? '';
    _deliveryAddress = draft.deliveryAddress ?? '';
    _riderName = draft.riderName ?? '';
    _deliveryFee = draft.deliveryFee;
    _extraCharges = draft.extraCharges;
    _discountType = draft.discountType;
    _discountValue = draft.discountAmount;
    _currentNavIndex = 1; // Switch view to POS Billing terminal!
    _cartResetVersion++;

    notifyListeners();
  }

  void deleteDraft(String localId) {
    _drafts.removeWhere((d) => d.localId == localId);
    _orders.removeWhere((o) => o.localId == localId);
    if (_editingDraftLocalId == localId) {
      _editingDraftLocalId = null;
    }
    notifyListeners();
  }

  Future<OrderModel> submitOrderFromDraft(OrderModel draft, {String paymentMethod = 'Cash'}) async {
    OrderModel completedOrder = OrderModel(
      localId: draft.localId,
      serverId: draft.serverId,
      orderNumber: draft.orderNumber ?? int.tryParse(draft.localId),
      tableId: draft.tableId,
      orderType: draft.orderType,
      customerName: draft.customerName,
      customerPhone: draft.customerPhone,
      deliveryAddress: draft.deliveryAddress,
      subtotal: draft.subtotal,
      tax: draft.tax,
      deliveryFee: draft.deliveryFee,
      total: draft.total,
      paymentMethod: paymentMethod,
      paymentStatus: 'paid',
      status: _bypassKitchen ? 'completed' : 'pending',
      synced: false,
      createdAt: draft.createdAt,
      items: draft.items,
    );

    await _dbService.saveOrder(completedOrder);

    int idx = _orders.indexWhere((o) => o.localId == draft.localId);
    if (idx > -1) {
      _orders[idx] = completedOrder;
    } else {
      _orders.insert(0, completedOrder);
    }

    _drafts.removeWhere((d) => d.localId == draft.localId);
    if (draft.tableId != null) {
      updateTableStatusLocal(draft.tableId!, 'available');
    }

    if (_editingDraftLocalId == draft.localId) {
      _editingDraftLocalId = null;
      clearCart();
    }

    _syncService.autoSyncPendingOrders().then((_) {
      loadLocalData();
    });

    notifyListeners();
    return completedOrder;
  }

  void updateOrder(OrderModel updated) {
    int idx = _orders.indexWhere((o) => o.localId == updated.localId);
    if (idx > -1) {
      _orders[idx] = updated;
      _dbService.saveOrder(updated);
      notifyListeners();
    }
  }

  // --- Order Status Management ---
  void updateOrderStatus(String localId, String newStatus) {
    updateOrderStatusAsync(localId, newStatus);
  }

  Future<void> updateOrderStatusAsync(String localId, String newStatus) async {
    int idx = _orders.indexWhere((o) => o.localId == localId || (o.serverId != null && o.serverId.toString() == localId));
    if (idx > -1) {
      OrderModel old = _orders[idx];
      OrderModel updated = OrderModel(
        localId: old.localId,
        serverId: old.serverId,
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
        paymentStatus: newStatus == 'completed' ? 'paid' : old.paymentStatus,
        status: newStatus,
        synced: false,
        createdAt: old.createdAt,
        items: old.items,
      );

      _orders[idx] = updated;
      _orders = _deduplicateOrders(_orders);
      _drafts = _orders.where((o) => o.paymentStatus == 'unpaid' && o.status != 'completed' && o.status != 'cancelled').toList();
      _drafts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _dbService.saveOrder(updated);

      if (old.serverId != null) {
        await ApiService.updateOrderStatus(
          old.serverId!, 
          newStatus, 
          paymentStatus: newStatus == 'completed' ? 'paid' : null,
        );
      }
      await _syncService.autoSyncPendingOrders();
      notifyListeners();
    }
  }

  void cancelOrder(String localId) {
    updateOrderStatus(localId, 'cancelled');
  }

  Future<void> updateOrderPaymentStatus(String localId, String newPaymentStatus) async {
    int idx = _orders.indexWhere((o) => o.localId == localId || (o.serverId != null && o.serverId.toString() == localId));
    if (idx > -1) {
      OrderModel old = _orders[idx];
      OrderModel updated = OrderModel(
        localId: old.localId,
        serverId: old.serverId,
        orderNumber: old.orderNumber,
        tableId: old.tableId,
        orderType: old.orderType,
        customerName: old.customerName,
        customerPhone: old.customerPhone,
        deliveryAddress: old.deliveryAddress,
        riderName: old.riderName,
        subtotal: old.subtotal,
        tax: old.tax,
        deliveryFee: old.deliveryFee,
        extraCharges: old.extraCharges,
        discountType: old.discountType,
        discountAmount: old.discountAmount,
        total: old.total,
        paymentMethod: old.paymentMethod,
        paymentStatus: newPaymentStatus,
        status: old.status,
        synced: false,
        isUpdated: old.isUpdated,
        createdAt: old.createdAt,
        items: old.items,
      );

      _orders[idx] = updated;
      _orders = _deduplicateOrders(_orders);
      _drafts = _orders.where((o) => o.paymentStatus == 'unpaid' && o.status != 'completed' && o.status != 'cancelled').toList();
      _drafts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _dbService.saveOrder(updated);

      if (old.serverId != null) {
        await ApiService.updateOrderStatus(
          old.serverId!, 
          old.status, 
          paymentStatus: newPaymentStatus,
        );
      }
      await _syncService.autoSyncPendingOrders();
      notifyListeners();
    }
  }

  Future<void> confirmOrderUpdate(String localId) async {
    int idx = _orders.indexWhere((o) => o.localId == localId);
    if (idx > -1) {
      OrderModel old = _orders[idx];
      List<CartItem> updatedItems = old.items.map((i) => CartItem(
        menuItemId: i.menuItemId,
        variantId: i.variantId,
        cartKey: i.cartKey,
        name: i.name,
        price: i.price,
        qty: i.qty,
        isNew: false,
      )).toList();

      OrderModel updated = OrderModel(
        localId: old.localId,
        serverId: old.serverId,
        orderNumber: old.orderNumber,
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
        synced: false,
        isUpdated: false,
        createdAt: old.createdAt,
        items: updatedItems,
      );

      _orders[idx] = updated;
      await _dbService.saveOrder(updated);
      notifyListeners();

      if (old.serverId != null) {
        await ApiService.confirmOrderUpdate(old.serverId!);
      }
    }
  }

  // --- Complete Order (Offline-First) ---
  Future<OrderModel> submitOrder() async {
    if (_cart.isEmpty) throw Exception('Cart is empty');

    int? tableIdToMarkAvailable = _selectedTableId;
    String localId = _editingDraftLocalId ?? await getNextOrderNumber();
    int? existingServerId;
    int? existingOrderNumber;
    try {
      var existing = _orders.firstWhere((o) => o.localId == localId);
      existingServerId = existing.serverId;
      existingOrderNumber = existing.orderNumber;
    } catch (_) {}

    OrderModel order = OrderModel(
      localId: localId,
      serverId: existingServerId,
      orderNumber: existingOrderNumber ?? int.tryParse(localId),
      tableId: _selectedTableId,
      orderType: _orderType,
      customerName: _customerName.isEmpty 
          ? (_selectedTableId != null ? 'Table $_selectedTableId' : 'Walk-in') 
          : _customerName,
      customerPhone: _customerPhone,
      deliveryAddress: _deliveryAddress,
      riderName: _riderName,
      subtotal: subtotal,
      tax: tax,
      deliveryFee: _deliveryFee,
      extraCharges: _extraCharges,
      discountType: _discountType,
      discountAmount: discountAmount,
      total: total,
      paymentMethod: _paymentMethod,
      paymentStatus: (['cod', 'cash on delivery'].contains(_paymentMethod.toLowerCase().trim())) ? 'unpaid' : 'paid',
      status: _bypassKitchen ? 'completed' : 'pending',
      synced: false,
      isUpdated: false,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      items: List.from(_cart),
    );

    await _dbService.saveOrder(order);

    int existingIdx = _orders.indexWhere((o) => o.localId == localId);
    if (existingIdx > -1) {
      _orders[existingIdx] = order;
    } else {
      _orders.insert(0, order);
    }

    _drafts.removeWhere((d) => d.localId == localId);
    if (tableIdToMarkAvailable != null) {
      updateTableStatusLocal(tableIdToMarkAvailable, 'available');
    }
    _editingDraftLocalId = null;

    clearCart();

    // Trigger async sync if online
    _syncService.autoSyncPendingOrders().then((_) {
      loadLocalData();
    });

    return order;
  }

  Future<DayClosingModel> closeBusinessDay({
    required double actualCash,
    String? notes,
  }) async {
    DateTime bDate = getBusinessDate();
    String dateStr = "${bDate.year}-${bDate.month.toString().padLeft(2, '0')}-${bDate.day.toString().padLeft(2, '0')}";

    // Calculate sales for active business day
    List<OrderModel> activeOrders = _orders.where((o) {
      if (o.status == 'cancelled') return false;
      DateTime orderBDate = getBusinessDate(timestamp: o.createdAtLocal);
      return orderBDate.year == bDate.year && orderBDate.month == bDate.month && orderBDate.day == bDate.day;
    }).toList();

    double totalSales = activeOrders.fold(0.0, (sum, o) => sum + o.total);
    double cashSales = activeOrders.where((o) => o.paymentMethod.toLowerCase().contains('cash')).fold(0.0, (sum, o) => sum + o.total);
    double cardSales = activeOrders.where((o) => o.paymentMethod.toLowerCase().contains('card')).fold(0.0, (sum, o) => sum + o.total);
    double onlineSales = totalSales - cashSales - cardSales;

    double totalExpenses = _expenses.fold(0.0, (sum, e) => sum + e.amount);
    double expectedCash = _openingCash + cashSales - totalExpenses;
    double cashDiff = actualCash - expectedCash;

    DayClosingModel closing = DayClosingModel(
      businessDate: dateStr,
      openingCash: _openingCash,
      expectedCash: expectedCash,
      actualCash: actualCash,
      cashDifference: cashDiff,
      totalSales: totalSales,
      cashSales: cashSales,
      cardSales: cardSales,
      onlineSales: onlineSales,
      totalExpenses: totalExpenses,
      notes: notes,
      closedAt: DateTime.now().toIso8601String(),
    );

    _dayClosings.insert(0, closing);
    await _dbService.saveDayClosing(closing);

    try {
      await ApiService.closeShift(closing.toJson());
    } catch (e) {
      if (kDebugMode) print('Close shift API sync error: $e');
    }

    notifyListeners();
    return closing;
  }

  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    return await ApiService.changePassword(currentPassword, newPassword);
  }

  Future<TableModel> addTable(String tableNumber, int capacity) async {
    try {
      var response = await ApiService.createTable(tableNumber, capacity);
      TableModel newTable;
      if (response['table'] != null) {
        newTable = TableModel.fromJson(response['table']);
      } else {
        newTable = TableModel(
          id: DateTime.now().millisecondsSinceEpoch,
          tableNumber: tableNumber,
          capacity: capacity,
          status: 'available',
        );
      }
      _tables.add(newTable);
      await _dbService.saveTables(_tables);
      notifyListeners();
      return newTable;
    } catch (e) {
      TableModel newTable = TableModel(
        id: DateTime.now().millisecondsSinceEpoch,
        tableNumber: tableNumber,
        capacity: capacity,
        status: 'available',
      );
      _tables.add(newTable);
      await _dbService.saveTables(_tables);
      notifyListeners();
      return newTable;
    }
  }

  Future<void> updateTable(int id, {String? tableNumber, int? capacity, String? status}) async {
    int idx = _tables.indexWhere((t) => t.id == id);
    if (idx > -1) {
      TableModel old = _tables[idx];
      TableModel updated = TableModel(
        id: old.id,
        tableNumber: tableNumber ?? old.tableNumber,
        capacity: capacity ?? old.capacity,
        status: status ?? old.status,
      );
      _tables[idx] = updated;
      await _dbService.saveTables(_tables);
      notifyListeners();

      await ApiService.updateTable(id, tableNumber: tableNumber, capacity: capacity, status: status);
    }
  }

  Future<void> deleteTable(int id) async {
    _tables.removeWhere((t) => t.id == id);
    await _dbService.saveTables(_tables);
    notifyListeners();

    await ApiService.deleteTable(id);
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}

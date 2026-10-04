class MenuCategory {
  final int id;
  final String name;
  final String? description;

  MenuCategory({required this.id, required this.name, this.description});

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
  };
}

class MenuItemVariant {
  final int id;
  final int menuItemId;
  final String name;
  final double price;
  final double costPrice;

  MenuItemVariant({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    this.costPrice = 0.0,
  });

  factory MenuItemVariant.fromJson(Map<String, dynamic> json) {
    return MenuItemVariant(
      id: json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0,
      menuItemId: json['menu_item_id'] != null ? (int.tryParse(json['menu_item_id'].toString()) ?? 0) : 0,
      name: json['name']?.toString() ?? '',
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      costPrice: double.tryParse((json['cost_price'] ?? 0).toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'menu_item_id': menuItemId,
    'name': name,
    'price': price,
    'cost_price': costPrice,
  };
}

class DealSubItem {
  final int id;
  final int? variantId;
  final String name;
  final String? variantName;
  final int quantity;

  DealSubItem({
    required this.id,
    this.variantId,
    required this.name,
    this.variantName,
    required this.quantity,
  });

  factory DealSubItem.fromJson(Map<String, dynamic> json) {
    return DealSubItem(
      id: json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0,
      variantId: json['variant_id'] != null
          ? int.tryParse(json['variant_id'].toString())
          : (json['pivot']?['variant_id'] != null ? int.tryParse(json['pivot']['variant_id'].toString()) : null),
      name: json['name']?.toString() ?? '',
      variantName: json['variant_name']?.toString() ?? json['pivot']?['variant_name']?.toString(),
      quantity: int.tryParse(json['pivot']?['quantity']?.toString() ?? json['quantity']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    if (variantId != null) 'variant_id': variantId,
    'name': name,
    if (variantName != null) 'variant_name': variantName,
    'quantity': quantity,
  };
}

class MenuItem {
  final int id;
  final int categoryId;
  final String name;
  final String? description;
  final double price;
  final double costPrice;
  final int stockQuantity;
  final String? image;
  final bool isDeal;
  final List<MenuItemVariant> variants;
  final List<DealSubItem> dealItems;

  MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.costPrice = 0.0,
    required this.stockQuantity,
    this.image,
    this.isDeal = false,
    this.variants = const [],
    this.dealItems = const [],
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    var rawVars = json['variants'] as List? ?? [];
    List<MenuItemVariant> parsedVars = [];
    for (var v in rawVars) {
      if (v is Map) {
        try {
          parsedVars.add(MenuItemVariant.fromJson(Map<String, dynamic>.from(v)));
        } catch (_) {}
      }
    }

    var rawDeals = json['deal_items'] as List? ?? json['dealItems'] as List? ?? [];
    List<DealSubItem> parsedDeals = [];
    for (var d in rawDeals) {
      if (d is Map) {
        try {
          parsedDeals.add(DealSubItem.fromJson(Map<String, dynamic>.from(d)));
        } catch (_) {}
      }
    }

    return MenuItem(
      id: json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0,
      categoryId: json['category_id'] != null ? (int.tryParse(json['category_id'].toString()) ?? 0) : 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      costPrice: double.tryParse((json['cost_price'] ?? 0).toString()) ?? 0.0,
      stockQuantity: json['stock_quantity'] != null ? (int.tryParse(json['stock_quantity'].toString()) ?? 0) : 0,
      image: json['image']?.toString(),
      isDeal: json['is_deal'] == 1 || json['is_deal'] == true || json['is_deal'] == '1' || json['is_deal'] == 'true',
      variants: parsedVars,
      dealItems: parsedDeals,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'category_id': categoryId,
    'name': name,
    'description': description,
    'price': price,
    'cost_price': costPrice,
    'stock_quantity': stockQuantity,
    'image': image,
    'is_deal': isDeal ? 1 : 0,
    'variants': variants.map((v) => v.toJson()).toList(),
    'deal_items': dealItems.map((d) => d.toJson()).toList(),
  };
}

class TableModel {
  final int id;
  final String tableNumber;
  final int capacity;
  final String status; // available | occupied | reserved | cleaning

  TableModel({
    required this.id,
    required this.tableNumber,
    required this.capacity,
    required this.status,
  });

  String get cleanNumber => tableNumber.replaceAll(RegExp(r'^table\s*', caseSensitive: false), '').trim();

  factory TableModel.fromJson(Map<String, dynamic> json) {
    int parsedId = 0;
    if (json['id'] != null) {
      parsedId = int.tryParse(json['id'].toString()) ?? 0;
    }
    int parsedCapacity = 4;
    if (json['capacity'] != null) {
      parsedCapacity = int.tryParse(json['capacity'].toString()) ?? 4;
    }
    String tNum = (json['table_number'] ?? json['number'] ?? json['name'] ?? '').toString();

    return TableModel(
      id: parsedId,
      tableNumber: tNum,
      capacity: parsedCapacity,
      status: json['status']?.toString() ?? 'available',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'table_number': tableNumber,
    'capacity': capacity,
    'status': status,
  };
}

class CartItem {
  final int menuItemId;
  final int? variantId;
  final String? variantName;
  final String cartKey;
  final String name;
  final double price;
  int qty;
  final bool isNew;
  final bool isDeal;
  final List<DealSubItem> dealItems;

  CartItem({
    required this.menuItemId,
    this.variantId,
    this.variantName,
    required this.cartKey,
    required this.name,
    required this.price,
    required this.qty,
    this.isNew = false,
    this.isDeal = false,
    this.dealItems = const [],
  });

  Map<String, dynamic> toJson() => {
    'menu_item_id': menuItemId,
    'variant_id': variantId,
    'variant_name': variantName,
    'cart_key': cartKey,
    'name': name,
    'price': price,
    'qty': qty,
    'is_new': isNew ? 1 : 0,
    'is_deal': isDeal ? 1 : 0,
    'deal_items': dealItems.map((d) => d.toJson()).toList(),
  };
}

class OrderModel {
  final String localId;
  final int? serverId;
  final int? orderNumber;
  final int? tableId;
  final String orderType; // takeaway | dine_in | delivery
  final String customerName;
  final String? customerPhone;
  final String? deliveryAddress;
  final String? riderName;
  final double subtotal;
  final double tax;
  final double deliveryFee;
  final double extraCharges;
  final String discountType;
  final double discountAmount;
  final double total;
  final String paymentMethod;
  final String paymentStatus;
  final String status;
  final bool synced;
  final bool isUpdated;
  final String createdAt;
  final List<CartItem> items;

  OrderModel({
    required this.localId,
    this.serverId,
    this.orderNumber,
    this.tableId,
    required this.orderType,
    required this.customerName,
    this.customerPhone,
    this.deliveryAddress,
    this.riderName,
    required this.subtotal,
    required this.tax,
    required this.deliveryFee,
    this.extraCharges = 0.0,
    this.discountType = 'fixed',
    this.discountAmount = 0.0,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    this.synced = false,
    this.isUpdated = false,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    String? extractedLocalId = json['local_id']?.toString();
    if (extractedLocalId == null && json['notes'] != null) {
      RegExp regExp = RegExp(r'\[LOCAL_ID:(.+?)\]');
      Match? match = regExp.firstMatch(json['notes'].toString());
      if (match != null) {
        extractedLocalId = match.group(1);
      }
    }
    String finalLocalId = extractedLocalId ?? json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();

    int? parsedServerId;
    if (json['id'] != null) {
      parsedServerId = int.tryParse(json['id'].toString());
    } else if (json['server_id'] != null) {
      parsedServerId = int.tryParse(json['server_id'].toString());
    }

    int? parsedTableId;
    if (json['table_id'] != null) {
      parsedTableId = int.tryParse(json['table_id'].toString());
    }

    return OrderModel(
      localId: finalLocalId,
      serverId: parsedServerId,
      orderNumber: json['order_number'] != null ? int.tryParse(json['order_number'].toString()) : null,
      tableId: parsedTableId,
      orderType: json['order_type']?.toString() ?? 'takeaway',
      customerName: json['customer_name']?.toString() ?? 'Walk-in',
      customerPhone: json['customer_phone']?.toString(),
      deliveryAddress: json['delivery_address']?.toString(),
      riderName: json['rider_name']?.toString(),
      subtotal: double.tryParse((json['subtotal'] ?? 0).toString()) ?? 0.0,
      tax: double.tryParse((json['tax'] ?? 0).toString()) ?? 0.0,
      deliveryFee: double.tryParse((json['delivery_fee'] ?? 0).toString()) ?? 0.0,
      extraCharges: double.tryParse((json['extra_charges'] ?? 0).toString()) ?? 0.0,
      discountType: json['discount_type']?.toString() ?? 'fixed',
      discountAmount: double.tryParse((json['discount_amount'] ?? json['discount'] ?? 0).toString()) ?? 0.0,
      total: double.tryParse((json['total'] ?? 0).toString()) ?? 0.0,
      paymentMethod: json['payment_method']?.toString() ?? 'Cash',
      paymentStatus: json['payment_status']?.toString() ?? 'paid',
      status: json['status']?.toString() ?? 'completed',
      synced: json['synced'] == 1 || json['synced'] == true || json['synced'] == '1' || json['synced'] == 'true' || json['id'] != null,
      isUpdated: json['is_updated'] == 1 || json['is_updated'] == true || json['is_updated'] == '1' || json['is_updated'] == 'true',
      createdAt: json['created_at']?.toString() ?? DateTime.now().toIso8601String(),
      items: (json['items'] as List? ?? json['order_items'] as List? ?? json['orderItems'] as List? ?? []).map((i) {
        if (i is! Map) return null;
        var rawDeals = i['deal_items'] as List? ?? i['dealItems'] as List? ?? [];
        if (rawDeals.isEmpty && i['menu_item'] is Map) {
          rawDeals = i['menu_item']['deal_items'] as List? ?? i['menu_item']['dealItems'] as List? ?? [];
        }
        List<DealSubItem> parsedDeals = [];
        for (var d in rawDeals) {
          if (d is Map) {
            try {
              parsedDeals.add(DealSubItem.fromJson(Map<String, dynamic>.from(d)));
            } catch (_) {}
          }
        }
        bool isDeal = i['is_deal'] == 1 || i['is_deal'] == true || (i['menu_item'] is Map && (i['menu_item']['is_deal'] == 1 || i['menu_item']['is_deal'] == true)) || parsedDeals.isNotEmpty;
        return CartItem(
          menuItemId: int.tryParse((i['menu_item_id'] ?? i['id'] ?? 0).toString()) ?? 0,
          variantId: i['variant_id'] != null ? int.tryParse(i['variant_id'].toString()) : null,
          variantName: i['variant_name']?.toString() ?? (i['variant'] is Map ? i['variant']['name']?.toString() : null),
          cartKey: i['cart_key']?.toString() ?? '${i['menu_item_id'] ?? i['id']}',
          name: (i['menu_item'] is Map && i['menu_item']['name'] != null)
              ? i['menu_item']['name'].toString()
              : (i['name']?.toString() ?? i['notes']?.toString() ?? 'Item'),
          price: double.tryParse((i['price'] ?? 0).toString()) ?? 0.0,
          qty: int.tryParse((i['quantity'] ?? i['qty'] ?? 1).toString()) ?? 1,
          isNew: i['is_new'] == 1 || i['is_new'] == true,
          isDeal: isDeal,
          dealItems: parsedDeals,
        );
      }).whereType<CartItem>().toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'local_id': localId,
    'server_id': serverId,
    'order_number': orderNumber,
    'table_id': tableId,
    'order_type': orderType,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'delivery_address': deliveryAddress,
    'rider_name': riderName,
    'subtotal': subtotal,
    'tax': tax,
    'delivery_fee': deliveryFee,
    'extra_charges': extraCharges,
    'discount_type': discountType,
    'discount_amount': discountAmount,
    'discount': discountAmount,
    'total': total,
    'payment_method': paymentMethod,
    'payment_status': paymentStatus,
    'status': status,
    'synced': synced ? 1 : 0,
    'is_updated': isUpdated ? 1 : 0,
    'created_at': createdAt,
    'items': items.map((i) => i.toJson()).toList(),
  };

  DateTime get createdAtLocal {
    if (createdAt.trim().isEmpty) return DateTime.now();
    try {
      String formatted = createdAt.trim();
      if (!formatted.contains('T') && formatted.contains(' ')) {
        formatted = formatted.replaceFirst(' ', 'T');
      }
      if (!formatted.endsWith('Z') && !RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(formatted)) {
        if (serverId != null) {
          formatted = '${formatted}Z';
        }
      }
      DateTime parsed = DateTime.parse(formatted);
      return parsed.toLocal();
    } catch (_) {
      return DateTime.now();
    }
  }

  String get formattedCreatedAt {
    DateTime dt = createdAtLocal;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String monthStr = months[dt.month - 1];
    String dayStr = dt.day.toString().padLeft(2, '0');
    int hour = dt.hour;
    String ampm = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12;
    if (hour12 == 0) hour12 = 12;
    String hourStr = hour12.toString().padLeft(2, '0');
    String minuteStr = dt.minute.toString().padLeft(2, '0');
    return '$monthStr $dayStr, ${dt.year} $hourStr:$minuteStr $ampm';
  }

  String get displayOrderNum {
    if (orderNumber != null && orderNumber! > 0) {
      return '$orderNumber';
    }
    if (localId.startsWith('OFF-')) {
      return localId.replaceFirst('OFF-', '');
    }
    if (localId.length > 8) {
      int? parsed = int.tryParse(localId);
      if (parsed != null && parsed > 1000000) {
        return '${parsed % 100000}';
      }
    }
    return localId;
  }
}

class InventoryModel {
  final int id;
  final String name;
  final String unit;
  final double quantity;
  final double minQuantity;
  final String? expiryDate;

  InventoryModel({
    required this.id,
    required this.name,
    required this.unit,
    required this.quantity,
    required this.minQuantity,
    this.expiryDate,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['id'],
      name: json['name'] ?? '',
      unit: json['unit'] ?? 'kg',
      quantity: double.tryParse(json['quantity'].toString()) ?? 0.0,
      minQuantity: double.tryParse(json['min_quantity'].toString()) ?? 0.0,
      expiryDate: json['expiry_date'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'unit': unit,
    'quantity': quantity,
    'min_quantity': minQuantity,
    'expiry_date': expiryDate,
  };
}

class ExpenseModel {
  final int id;
  final String title;
  final double amount;
  final String category;
  final String date;
  final String? notes;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? json['description'] ?? json['notes'] ?? 'Expense',
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      category: json['category'] ?? 'Other',
      date: json['date'] ?? DateTime.now().toIso8601String().substring(0, 10),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category,
    'date': date,
    'notes': notes,
  };
}

class StaffModel {
  final int id;
  final String name;
  final String role;
  final String phone;
  final String shift;
  final String status;

  StaffModel({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    this.shift = 'Morning',
    this.status = 'Active',
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      role: json['role'] ?? 'Staff',
      phone: json['phone'] ?? '',
      shift: json['shift'] ?? 'Morning',
      status: json['status'] ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'phone': phone,
    'shift': shift,
    'status': status,
  };
}


class DayClosingModel {
  final int? id;
  final String businessDate;
  final double openingCash;
  final double expectedCash;
  final double actualCash;
  final double cashDifference;
  final double totalSales;
  final double cashSales;
  final double cardSales;
  final double onlineSales;
  final double totalExpenses;
  final String? notes;
  final String? closedAt;

  DayClosingModel({
    this.id,
    required this.businessDate,
    this.openingCash = 0.0,
    this.expectedCash = 0.0,
    required this.actualCash,
    this.cashDifference = 0.0,
    this.totalSales = 0.0,
    this.cashSales = 0.0,
    this.cardSales = 0.0,
    this.onlineSales = 0.0,
    this.totalExpenses = 0.0,
    this.notes,
    this.closedAt,
  });

  factory DayClosingModel.fromJson(Map<String, dynamic> json) {
    return DayClosingModel(
      id: json['id'],
      businessDate: json['business_date'] ?? '',
      openingCash: double.tryParse(json['opening_cash']?.toString() ?? '0') ?? 0.0,
      expectedCash: double.tryParse(json['expected_cash']?.toString() ?? '0') ?? 0.0,
      actualCash: double.tryParse(json['actual_cash']?.toString() ?? '0') ?? 0.0,
      cashDifference: double.tryParse(json['cash_difference']?.toString() ?? '0') ?? 0.0,
      totalSales: double.tryParse(json['total_sales']?.toString() ?? '0') ?? 0.0,
      cashSales: double.tryParse(json['cash_sales']?.toString() ?? '0') ?? 0.0,
      cardSales: double.tryParse(json['card_sales']?.toString() ?? '0') ?? 0.0,
      onlineSales: double.tryParse(json['online_sales']?.toString() ?? '0') ?? 0.0,
      totalExpenses: double.tryParse(json['total_expenses']?.toString() ?? '0') ?? 0.0,
      notes: json['notes'],
      closedAt: json['closed_at'] ?? json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'business_date': businessDate,
    'opening_cash': openingCash,
    'expected_cash': expectedCash,
    'actual_cash': actualCash,
    'cash_difference': cashDifference,
    'total_sales': totalSales,
    'cash_sales': cashSales,
    'card_sales': cardSales,
    'online_sales': onlineSales,
    'total_expenses': totalExpenses,
    'notes': notes,
    'closed_at': closedAt,
  };
}

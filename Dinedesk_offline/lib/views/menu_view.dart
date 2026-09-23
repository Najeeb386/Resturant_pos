import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class MenuView extends StatefulWidget {
  const MenuView({super.key});

  @override
  State<MenuView> createState() => _MenuViewState();
}

class _MenuViewState extends State<MenuView> {
  int _activeTab = 0; // 0 = Menu Items, 1 = Categories
  String _searchQuery = '';
  int? _selectedCategoryFilter; // null = All Categories
  String _stockFilter = 'All Stock'; // All Stock | In Stock | Out of Stock

  TableCell _tableCell(Widget child, {EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12), TableCellVerticalAlignment alignment = TableCellVerticalAlignment.middle}) {
    return TableCell(
      verticalAlignment: alignment,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Filter menu items
    final filteredMenuItems = provider.menuItems.where((item) {
      bool matchesSearch = item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (item.description != null && item.description!.toLowerCase().contains(_searchQuery.toLowerCase()));
      bool matchesCategory = _selectedCategoryFilter == null || item.categoryId == _selectedCategoryFilter;
      bool matchesStock = _stockFilter == 'All Stock' ||
          (_stockFilter == 'In Stock' && item.stockQuantity > 0) ||
          (_stockFilter == 'Out of Stock' && item.stockQuantity <= 0);
      return matchesSearch && matchesCategory && matchesStock;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar Header & Action Buttons
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Menu Management',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your menu items, custom sizes/variants, categories, and stock.',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // + Category Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      onPressed: () => _showAddEditCategoryDialog(context, provider),
                      icon: const Icon(Icons.add, size: 18, color: Color(0xFF374151)),
                      label: const Text(
                        'Category',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // + Menu Item Button
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF5722),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onPressed: () => _showAddEditItemDialog(context, provider),
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text(
                        'Menu Item',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Search Bar & Filter Dropdowns (Mobile Responsive Wrap)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320, minWidth: 200),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      style: const TextStyle(fontSize: 13),
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: const InputDecoration(
                        hintText: 'Search menu items...',
                        hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                        prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Icon(Icons.filter_alt_outlined, size: 18, color: Colors.grey),
                    // Category Filter Dropdown
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          value: _selectedCategoryFilter,
                          hint: const Text('All Categories', style: TextStyle(fontSize: 13, color: Color(0xFF374151))),
                          style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('All Categories'),
                            ),
                            ...provider.categories.map((c) => DropdownMenuItem<int?>(
                                  value: c.id,
                                  child: Text(c.name),
                                )),
                          ],
                          onChanged: (val) => setState(() => _selectedCategoryFilter = val),
                        ),
                      ),
                    ),
                    // Stock Filter Dropdown
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _stockFilter,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                          items: const [
                            DropdownMenuItem(value: 'All Stock', child: Text('All Stock')),
                            DropdownMenuItem(value: 'In Stock', child: Text('In Stock')),
                            DropdownMenuItem(value: 'Out of Stock', child: Text('Out of Stock')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _stockFilter = val);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Tabs Bar (Menu Items vs Categories)
            Container(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
              ),
              child: Row(
                children: [
                  _tabBtn('Menu Items (${provider.menuItems.length})', 0),
                  const SizedBox(width: 12),
                  _tabBtn('Categories (${provider.categories.length})', 1),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Content
            _activeTab == 0
                ? _buildMenuItemsTable(context, provider, filteredMenuItems)
                : _buildCategoriesTable(context, provider),
          ],
        ),
      ),
    );
  }

  Widget _tabBtn(String label, int index) {
    bool isSelected = _activeTab == index;
    return InkWell(
      onTap: () => setState(() => _activeTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFFFF5722) : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xFFFF5722) : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItemsTable(BuildContext context, AppProvider provider, List<MenuItem> items) {
    if (items.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.restaurant_menu, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No menu items found.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 4),
            Text('Click "+ Menu Item" to create your first item.', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isMobile = constraints.maxWidth < 800;

            Widget tableWidget = Table(
              columnWidths: isMobile
                  ? const {
                      0: FixedColumnWidth(180),
                      1: FixedColumnWidth(100),
                      2: FixedColumnWidth(150),
                      3: FixedColumnWidth(90),
                      4: FixedColumnWidth(70),
                      5: FixedColumnWidth(100),
                      6: FixedColumnWidth(80),
                    }
                  : const {
                      0: FlexColumnWidth(2.5),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(2.0),
                      3: FlexColumnWidth(1.2),
                      4: FlexColumnWidth(1.0),
                      5: FlexColumnWidth(1.2),
                      6: FlexColumnWidth(1.0),
                    },
              children: [

                // Table Header
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade50),
                  children: [
                    _tableCell(const Text('Item Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Sale Price / Sizes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Cost Price', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Stock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Actions', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                  ],
                ),
                // Table Rows
                ...items.map((item) {
                  String catName = 'N/A';
                  try {
                    catName = provider.categories.firstWhere((c) => c.id == item.categoryId).name;
                  } catch (_) {}

                  bool hasVars = item.variants.isNotEmpty;
                  double minPrice = item.price;
                  double maxPrice = item.price;
                  if (hasVars) {
                    minPrice = item.variants.map((v) => v.price).reduce((a, b) => a < b ? a : b);
                    maxPrice = item.variants.map((v) => v.price).reduce((a, b) => a > b ? a : b);
                  }

                  String priceDisplay = hasVars
                      ? '${provider.currencySymbol}${minPrice.toStringAsFixed(2)} - ${provider.currencySymbol}${maxPrice.toStringAsFixed(2)}'
                      : '${provider.currencySymbol}${item.price.toStringAsFixed(2)}';

                  bool isAvailable = item.stockQuantity > 0;

                  return TableRow(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                    ),
                    children: [
                      // Item Name Cell
                      _tableCell(
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 36,
                                height: 36,
                                color: Colors.grey.shade100,
                                child: item.image != null && item.image!.isNotEmpty
                                    ? Image.network(
                                        ApiService.getImageUrl(item.image),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Center(child: Text('🍽️', style: TextStyle(fontSize: 16))),
                                      )
                                    : const Center(child: Text('🍽️', style: TextStyle(fontSize: 16))),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF111827))),
                                  if (hasVars) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '❖ ${item.variants.map((v) => v.name).join(", ")}',
                                      style: const TextStyle(fontSize: 10, color: Color(0xFF7E22CE), fontWeight: FontWeight.w600),
                                    ),
                                  ] else if (item.isDeal) ...[
                                    const SizedBox(height: 2),
                                    const Text('★ Combo / Deal', style: TextStyle(fontSize: 10, color: Color(0xFF0284C7), fontWeight: FontWeight.bold)),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Category Cell
                      _tableCell(Text(catName, style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)))),

                      // Sale Price / Sizes Cell
                      _tableCell(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              priceDisplay,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFFF5722)),
                            ),
                            if (hasVars) ...[
                              const SizedBox(height: 2),
                              Text('(${item.variants.length} Sizes)', style: const TextStyle(fontSize: 10, color: Color(0xFF7E22CE), fontWeight: FontWeight.bold)),
                            ],
                          ],
                        ),
                      ),

                      // Cost Price Cell
                      _tableCell(
                        Text(
                          '${provider.currencySymbol}${item.costPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFFF5722)),
                        ),
                      ),

                      // Stock Cell
                      _tableCell(Text('${item.stockQuantity}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF111827)))),

                      // Status Cell
                      _tableCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isAvailable ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isAvailable ? 'AVAILABLE' : 'OUT OF STOCK',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isAvailable ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                      ),

                      // Actions Cell
                      _tableCell(
                        Row(
                          children: [
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                              icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF6B7280)),
                              onPressed: () => _showAddEditItemDialog(context, provider, itemToEdit: item),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                              icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                              onPressed: () => _confirmDeleteMenuItem(context, provider, item),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ],
            );

            if (isMobile) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 780),
                  child: tableWidget,
                ),
              );
            }
            return tableWidget;
          },
        ),
      ),
    );
  }


  Widget _buildCategoriesTable(BuildContext context, AppProvider provider) {
    if (provider.categories.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.category_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('No categories created yet.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 4),
            Text('Click "+ Category" to add your first category.', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 480),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(3.0), // Category Name
                1: FlexColumnWidth(2.0), // Item Count
                2: FlexColumnWidth(1.0), // Actions
              },
              children: [
                TableRow(
                  decoration: BoxDecoration(color: Colors.grey.shade50),
                  children: [
                    _tableCell(const Text('Category Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Item Count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                    _tableCell(const Text('Actions', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF6B7280)))),
                  ],
                ),
                ...provider.categories.map((cat) {
                  int count = provider.menuItems.where((m) => m.categoryId == cat.id).length;
                  return TableRow(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
                    ),
                    children: [
                      _tableCell(
                        Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF111827))),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      _tableCell(
                        Text('$count item(s)', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      _tableCell(
                        Row(
                          children: [
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                              icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF6B7280)),
                              onPressed: () => _showAddEditCategoryDialog(context, provider, categoryToEdit: cat),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                              icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFEF4444)),
                              onPressed: () => _confirmDeleteCategory(context, provider, cat),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddEditCategoryDialog(BuildContext context, AppProvider provider, {MenuCategory? categoryToEdit}) {
    final isEdit = categoryToEdit != null;
    final nameCtrl = TextEditingController(text: categoryToEdit?.name ?? '');

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width > 420 ? 400 : MediaQuery.of(context).size.width * 0.9,
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Category' : 'Add Category',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Category Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
              const SizedBox(height: 6),
              TextField(
                controller: nameCtrl,
                autofocus: true,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'e.g. Pizza, Burgers, Drinks',
                  hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF374151))),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF5722),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () async {
                      final name = nameCtrl.text.trim();
                      if (name.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a Category Name'), backgroundColor: Colors.amber),
                        );
                        return;
                      }
                      if (isEdit) {
                        await provider.updateCategory(categoryToEdit.id, name);
                      } else {
                        await provider.addCategory(name);
                      }
                      if (context.mounted) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isEdit ? '✓ Category updated!' : '✓ Category created!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    child: Text(isEdit ? 'Save Changes' : 'Save Category', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteCategory(BuildContext context, AppProvider provider, MenuCategory cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Category', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete category "${cat.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await provider.deleteCategory(cat.id);
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category deleted'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteMenuItem(BuildContext context, AppProvider provider, MenuItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Menu Item', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await provider.deleteMenuItem(item.id);
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Menu item deleted'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // Exact Match Modal for Add / Edit Menu Item & Deal Builder (Image 2 + Screenshot)
  void _showAddEditItemDialog(BuildContext context, AppProvider provider, {MenuItem? itemToEdit}) {
    final bool isEdit = itemToEdit != null;
    final nameCtrl = TextEditingController(text: itemToEdit?.name ?? '');
    final priceCtrl = TextEditingController(text: itemToEdit?.price.toString() ?? '');
    final costPriceCtrl = TextEditingController(text: itemToEdit?.costPrice.toString() ?? '');
    final stockCtrl = TextEditingController(text: itemToEdit?.stockQuantity.toString() ?? '0');
    final descCtrl = TextEditingController(text: itemToEdit?.description ?? '');
    final imageCtrl = TextEditingController(text: itemToEdit?.image ?? '');
    final dealSearchCtrl = TextEditingController();

    int? selectedCatId = itemToEdit?.categoryId ?? (provider.categories.isNotEmpty ? provider.categories.first.id : null);
    bool isCombo = itemToEdit?.isDeal ?? false;
    bool hasMultipleSizes = itemToEdit != null && itemToEdit.variants.isNotEmpty;

    List<MenuItemVariant> variantsList = itemToEdit != null ? List.from(itemToEdit.variants) : [];
    List<Map<String, dynamic>> dealItemsList = itemToEdit != null && itemToEdit.dealItems.isNotEmpty
        ? itemToEdit.dealItems.map((d) => {
            'id': d.id,
            'variant_id': d.variantId,
            'quantity': d.quantity,
          }).toList()
        : [];

    String dealSearchQuery = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setModalState) {
          // Available non-deal items for combo builder
          final nonDealItems = provider.menuItems.where((m) => !m.isDeal && (isEdit ? m.id != itemToEdit.id : true)).toList();

          final searchResults = dealSearchQuery.trim().isEmpty
              ? <MenuItem>[]
              : nonDealItems.where((m) => m.name.toLowerCase().contains(dealSearchQuery.toLowerCase())).toList();

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width > 600 ? 560 : MediaQuery.of(context).size.width * 0.95,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title bar matching Image 2 & screenshot
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Edit Menu Item' : 'Add Menu Item',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                        onPressed: () => Navigator.pop(dialogCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Item/Deal Name
                          const Text('Item/Deal Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                          const SizedBox(height: 6),
                          TextField(
                            controller: nameCtrl,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Category Dropdown
                          const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<int?>(
                            value: selectedCatId,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
                            decoration: InputDecoration(
                              hintText: 'Select Category',
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            ),
                            items: provider.categories.map((c) {
                              return DropdownMenuItem<int?>(
                                value: c.id,
                                child: Text(c.name),
                              );
                            }).toList(),
                            onChanged: (val) => setModalState(() => selectedCatId = val),
                          ),
                          const SizedBox(height: 16),

                          // Checkbox Cards Row (Combo / Deal  &  Multiple Sizes / Variants)
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              // Combo / Deal Card
                              ConstrainedBox(
                                constraints: const BoxConstraints(minWidth: 150),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F9FF),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: const Color(0xFFBAE6FD)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Checkbox(
                                        value: isCombo,
                                        activeColor: const Color(0xFF0284C7),
                                        onChanged: (val) => setModalState(() {
                                          isCombo = val ?? false;
                                          if (isCombo) {
                                            hasMultipleSizes = false;
                                          }
                                        }),
                                      ),
                                      const Text(
                                        'Combo / Deal',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0369A1)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (!isCombo)
                                ConstrainedBox(
                                  constraints: const BoxConstraints(minWidth: 180),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFAF5FF),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0xFFE9D5FF)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Checkbox(
                                          value: hasMultipleSizes,
                                          activeColor: const Color(0xFF7E22CE),
                                          onChanged: (val) => setModalState(() {
                                            hasMultipleSizes = val ?? false;
                                            if (hasMultipleSizes && variantsList.isEmpty) {
                                              variantsList = [
                                                MenuItemVariant(id: 1, menuItemId: 0, name: 'Small', price: 300, costPrice: 150),
                                                MenuItemVariant(id: 2, menuItemId: 0, name: 'Medium', price: 500, costPrice: 250),
                                                MenuItemVariant(id: 3, menuItemId: 0, name: 'Large', price: 700, costPrice: 350),
                                              ];
                                            }
                                          }),
                                        ),
                                        const Flexible(
                                          child: Text(
                                            'Multiple Sizes / Variants',
                                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Price Inputs Row (Sale Price + Cost Price OR Sale Price + Initial Stock when Combo)
                          if (isCombo) ...[
                            // Sale Price & Initial Stock Row (Matching user screenshot)
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Sale Price (Rs)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: priceCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        style: const TextStyle(fontSize: 13),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Initial Stock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: stockCtrl,
                                        keyboardType: TextInputType.number,
                                        style: const TextStyle(fontSize: 13),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ] else if (!hasMultipleSizes) ...[
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Sale Price (Rs)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: priceCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        style: const TextStyle(fontSize: 13),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Cost Price (Rs)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                      const SizedBox(height: 6),
                                      TextField(
                                        controller: costPriceCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        style: const TextStyle(fontSize: 13),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ] else ...[
                            // Dynamic Variants Editor Container
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAF5FF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE9D5FF)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Sizes / Variants', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE))),
                                      InkWell(
                                        onTap: () {
                                          setModalState(() {
                                            variantsList.add(MenuItemVariant(
                                              id: DateTime.now().millisecondsSinceEpoch,
                                              menuItemId: 0,
                                              name: 'Size ${variantsList.length + 1}',
                                              price: 0.0,
                                              costPrice: 0.0,
                                            ));
                                          });
                                        },
                                        child: const Row(
                                          children: [
                                            Icon(Icons.add, size: 14, color: Color(0xFF7E22CE)),
                                            Text('Add Size', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE))),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...variantsList.asMap().entries.map((entry) {
                                    int idx = entry.key;
                                    MenuItemVariant v = entry.value;
                                    final vNameCtrl = TextEditingController(text: v.name);
                                    final vPriceCtrl = TextEditingController(text: v.price > 0 ? v.price.toString() : '');
                                    final vCostCtrl = TextEditingController(text: v.costPrice > 0 ? v.costPrice.toString() : '');

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: vNameCtrl,
                                              style: const TextStyle(fontSize: 12),
                                              decoration: InputDecoration(
                                                hintText: 'Size (e.g. Small)',
                                                isDense: true,
                                                fillColor: Colors.white,
                                                filled: true,
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                              ),
                                              onChanged: (val) {
                                                variantsList[idx] = MenuItemVariant(id: v.id, menuItemId: v.menuItemId, name: val, price: variantsList[idx].price, costPrice: variantsList[idx].costPrice);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: TextField(
                                              controller: vPriceCtrl,
                                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                              style: const TextStyle(fontSize: 12),
                                              decoration: InputDecoration(
                                                hintText: 'Sale Price',
                                                isDense: true,
                                                fillColor: Colors.white,
                                                filled: true,
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                              ),
                                              onChanged: (val) {
                                                double p = double.tryParse(val) ?? 0.0;
                                                variantsList[idx] = MenuItemVariant(id: v.id, menuItemId: v.menuItemId, name: variantsList[idx].name, price: p, costPrice: variantsList[idx].costPrice);
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: TextField(
                                              controller: vCostCtrl,
                                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                              style: const TextStyle(fontSize: 12),
                                              decoration: InputDecoration(
                                                hintText: 'Cost Price',
                                                isDense: true,
                                                fillColor: Colors.white,
                                                filled: true,
                                                contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                              ),
                                              onChanged: (val) {
                                                double c = double.tryParse(val) ?? 0.0;
                                                variantsList[idx] = MenuItemVariant(id: v.id, menuItemId: v.menuItemId, name: variantsList[idx].name, price: variantsList[idx].price, costPrice: c);
                                              },
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.close, size: 16, color: Colors.red),
                                            onPressed: () {
                                              setModalState(() {
                                                variantsList.removeAt(idx);
                                              });
                                            },
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Initial Stock (shown only when NOT a combo deal, as combo has it next to price)
                          if (!isCombo) ...[
                            const Text('Initial Stock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                            const SizedBox(height: 6),
                            TextField(
                              controller: stockCtrl,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Description (Optional)
                          const Text('Description (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                          const SizedBox(height: 6),
                          TextField(
                            controller: descCtrl,
                            maxLines: 3,
                            style: const TextStyle(fontSize: 13),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Deal Builder / Included Items Section (When isCombo is true - Exact match to screenshot)
                          if (isCombo) ...[
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Deal Builder / Included Items',
                                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setModalState(() {
                                            dealItemsList.add({'id': null, 'variant_id': null, 'quantity': 1});
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFAF5FF),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: const Color(0xFFE9D5FF)),
                                          ),
                                          child: const Row(
                                            children: [
                                              Icon(Icons.add, size: 14, color: Color(0xFF7E22CE)),
                                              SizedBox(width: 4),
                                              Text(
                                                'Add Row',
                                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE)),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Search or select items and choose specific sizes/variants included in this combo deal.',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                                  ),
                                  const SizedBox(height: 12),

                                  // Quick Search Bar for Deal Items
                                  TextField(
                                    controller: dealSearchCtrl,
                                    style: const TextStyle(fontSize: 12),
                                    onChanged: (val) => setModalState(() => dealSearchQuery = val),
                                    decoration: InputDecoration(
                                      hintText: 'Search item to add to deal (e.g. Zinger, Pizza)...',
                                      hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                                      isDense: true,
                                      prefixIcon: const Icon(Icons.search, size: 16, color: Colors.grey),
                                      suffixIcon: dealSearchQuery.isNotEmpty
                                          ? IconButton(
                                              icon: const Icon(Icons.close, size: 14, color: Colors.grey),
                                              onPressed: () {
                                                dealSearchCtrl.clear();
                                                setModalState(() => dealSearchQuery = '');
                                              },
                                            )
                                          : null,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      fillColor: const Color(0xFFFAF5FF),
                                      filled: true,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE9D5FF))),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFE9D5FF))),
                                    ),
                                  ),

                                  // Search overlay suggestions
                                  if (searchResults.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      constraints: const BoxConstraints(maxHeight: 160),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: const Color(0xFFE9D5FF)),
                                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6)],
                                      ),
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: searchResults.length,
                                        itemBuilder: (ctx, i) {
                                          final item = searchResults[i];
                                          return ListTile(
                                            dense: true,
                                            title: Text(item.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            subtitle: item.variants.isNotEmpty
                                                ? Text('${item.variants.length} Sizes (${item.variants.map((v) => v.name).join(", ")})', style: const TextStyle(fontSize: 10, color: Color(0xFF7E22CE)))
                                                : null,
                                            trailing: Text('${provider.currencySymbol}${item.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFFF5722))),
                                            onTap: () {
                                              setModalState(() {
                                                int? varId = item.variants.isNotEmpty ? item.variants.first.id : null;
                                                dealItemsList.add({'id': item.id, 'variant_id': varId, 'quantity': 1});
                                                dealSearchQuery = '';
                                                dealSearchCtrl.clear();
                                              });
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  ],

                                  const SizedBox(height: 10),

                                  // Included items list container
                                  if (dealItemsList.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'No items added to deal yet. Type above to search or click "+ Add Row".',
                                          style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    )
                                  else
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: dealItemsList.length,
                                      itemBuilder: (ctx, idx) {
                                        final dRow = dealItemsList[idx];
                                        int? selectedItemId = dRow['id'];
                                        int? selectedVarId = dRow['variant_id'];

                                        MenuItem? selectedItem;
                                        if (selectedItemId != null) {
                                          try {
                                            selectedItem = nonDealItems.firstWhere((m) => m.id == selectedItemId);
                                          } catch (_) {}
                                        }

                                        List<MenuItemVariant> availableVariants = selectedItem?.variants ?? [];

                                        return Container(
                                          margin: const EdgeInsets.only(bottom: 8),
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF9FAFB),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: Colors.grey.shade200),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: DropdownButtonFormField<int?>(
                                                      value: selectedItemId,
                                                      isExpanded: true,
                                                      style: const TextStyle(fontSize: 12, color: Color(0xFF111827)),
                                                      decoration: InputDecoration(
                                                        hintText: 'Select Menu Item',
                                                        hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                                                        isDense: true,
                                                        fillColor: Colors.white,
                                                        filled: true,
                                                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                                      ),
                                                      items: nonDealItems.map((m) {
                                                        return DropdownMenuItem<int?>(
                                                          value: m.id,
                                                          child: Text(
                                                            '${m.name} (${provider.currencySymbol}${m.price.toStringAsFixed(0)})${m.variants.isNotEmpty ? " [Multi-Size]" : ""}',
                                                            overflow: TextOverflow.ellipsis,
                                                          ),
                                                        );
                                                      }).toList(),
                                                      onChanged: (val) {
                                                        setModalState(() {
                                                          dealItemsList[idx]['id'] = val;
                                                          MenuItem? mObj;
                                                          try {
                                                            mObj = nonDealItems.firstWhere((m) => m.id == val);
                                                          } catch (_) {}
                                                          if (mObj != null && mObj.variants.isNotEmpty) {
                                                            dealItemsList[idx]['variant_id'] = mObj.variants.first.id;
                                                          } else {
                                                            dealItemsList[idx]['variant_id'] = null;
                                                          }
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  IconButton(
                                                    constraints: const BoxConstraints(),
                                                    padding: const EdgeInsets.all(4),
                                                    icon: const Icon(Icons.close, size: 16, color: Colors.red),
                                                    onPressed: () {
                                                      setModalState(() {
                                                        dealItemsList.removeAt(idx);
                                                      });
                                                    },
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Row(
                                                children: [
                                                  if (availableVariants.isNotEmpty) ...[
                                                    Expanded(
                                                      child: DropdownButtonFormField<int?>(
                                                        value: selectedVarId,
                                                        isExpanded: true,
                                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF7E22CE)),
                                                        decoration: InputDecoration(
                                                          hintText: 'Select Size',
                                                          hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                                                          isDense: true,
                                                          fillColor: const Color(0xFFFAF5FF),
                                                          filled: true,
                                                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFE9D5FF))),
                                                        ),
                                                        items: availableVariants.map((v) {
                                                          return DropdownMenuItem<int?>(
                                                            value: v.id,
                                                            child: Text('${v.name} (${provider.currencySymbol}${v.price.toStringAsFixed(0)})', overflow: TextOverflow.ellipsis),
                                                          );
                                                        }).toList(),
                                                        onChanged: (val) {
                                                          setModalState(() {
                                                            dealItemsList[idx]['variant_id'] = val;
                                                          });
                                                        },
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                  ],
                                                  const Text('Qty: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                                  SizedBox(
                                                    width: 55,
                                                    child: TextFormField(
                                                      initialValue: '${dRow['quantity'] ?? 1}',
                                                      keyboardType: TextInputType.number,
                                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                      textAlign: TextAlign.center,
                                                      decoration: InputDecoration(
                                                        isDense: true,
                                                        fillColor: Colors.white,
                                                        filled: true,
                                                        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                                      ),
                                                      onChanged: (val) {
                                                        int q = int.tryParse(val) ?? 1;
                                                        dealItemsList[idx]['quantity'] = q;
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else ...[
                            // Recipe / Ingredients (Optional) - Shown when not a combo deal
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Recipe / Ingredients (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                                InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Raw material deduction rule added.')),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFBFDBFE)),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.add, size: 14, color: Color(0xFF2563EB)),
                                        SizedBox(width: 2),
                                        Text('Add Ingredient', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'If added, raw materials will automatically deduct from Inventory when this item is sold.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                              ),
                              child: const Center(
                                child: Text('No recipe defined.', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Item Image (Optional)
                          const Text('Item Image (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.grey.shade100,
                                    side: BorderSide(color: Colors.grey.shade300),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  ),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Selected image file')),
                                    );
                                  },
                                  child: const Text('Choose file', style: TextStyle(fontSize: 11, color: Color(0xFF374151))),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    imageCtrl.text.isNotEmpty ? imageCtrl.text : 'No file chosen',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Action Buttons matching Image 2 & screenshot
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: BorderSide(color: Colors.grey.shade300),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: const Text('Cancel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF5722),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () async {
                            final String name = nameCtrl.text.trim();
                            final double salePrice = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
                            final double costPrice = double.tryParse(costPriceCtrl.text.trim()) ?? 0.0;
                            final int stock = int.tryParse(stockCtrl.text.trim()) ?? 0;

                            if (name.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter an Item Name'), backgroundColor: Colors.amber),
                              );
                              return;
                            }

                            if (provider.categories.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please create a Category first before adding a Menu Item'), backgroundColor: Colors.amber),
                              );
                              return;
                            }

                            int catId = selectedCatId ?? provider.categories.first.id;

                            // Build final deal items if isCombo is true
                            List<DealSubItem> finalDealItems = [];
                            if (isCombo) {
                              for (var dRow in dealItemsList) {
                                int? itemId = dRow['id'];
                                if (itemId != null) {
                                  MenuItem? mObj;
                                  try {
                                    mObj = nonDealItems.firstWhere((m) => m.id == itemId);
                                  } catch (_) {}
                                  if (mObj != null) {
                                    int? varId = dRow['variant_id'];
                                    MenuItemVariant? vObj;
                                    if (varId != null && mObj.variants.isNotEmpty) {
                                      try {
                                        vObj = mObj.variants.firstWhere((v) => v.id == varId);
                                      } catch (_) {}
                                    }
                                    finalDealItems.add(DealSubItem(
                                      id: mObj.id,
                                      variantId: vObj?.id,
                                      name: mObj.name,
                                      variantName: vObj?.name,
                                      quantity: dRow['quantity'] ?? 1,
                                    ));
                                  }
                                }
                              }
                            }

                            if (isEdit) {
                              MenuItem updated = MenuItem(
                                id: itemToEdit.id,
                                categoryId: catId,
                                name: name,
                                price: hasMultipleSizes && variantsList.isNotEmpty ? variantsList.first.price : salePrice,
                                costPrice: isCombo ? 0.0 : (hasMultipleSizes && variantsList.isNotEmpty ? variantsList.first.costPrice : costPrice),
                                stockQuantity: stock,
                                image: imageCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                isDeal: isCombo,
                                variants: (hasMultipleSizes && !isCombo) ? variantsList : [],
                                dealItems: isCombo ? finalDealItems : [],
                              );
                              await provider.updateMenuItem(updated);
                            } else {
                              MenuItem newItem = MenuItem(
                                id: DateTime.now().millisecondsSinceEpoch,
                                categoryId: catId,
                                name: name,
                                price: hasMultipleSizes && variantsList.isNotEmpty ? variantsList.first.price : salePrice,
                                costPrice: isCombo ? 0.0 : (hasMultipleSizes && variantsList.isNotEmpty ? variantsList.first.costPrice : costPrice),
                                stockQuantity: stock,
                                image: imageCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                isDeal: isCombo,
                                variants: (hasMultipleSizes && !isCombo) ? variantsList : [],
                                dealItems: isCombo ? finalDealItems : [],
                              );
                              await provider.addMenuItem(newItem);
                            }

                            if (context.mounted) {
                              Navigator.pop(dialogCtx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isEdit ? '✓ Menu Item updated successfully!' : '✓ Combo / Menu Item saved successfully!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          child: const Text('Save Item', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

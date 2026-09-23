import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class InventoryView extends StatefulWidget {
  const InventoryView({super.key});

  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  String _searchQuery = '';
  String _selectedFilter = 'all'; // all | low_stock | in_stock

  void _showAddInventoryDialog(BuildContext context, AppProvider provider) {
    final nameCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'kg');
    final qtyCtrl = TextEditingController(text: '10');
    final minQtyCtrl = TextEditingController(text: '2');
    DateTime? selectedExpiry;
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    List<String> commonUnits = ['kg', 'g', 'liters', 'ml', 'pcs', 'pack', 'box', 'can'];

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.inventory_2, color: Colors.deepOrange),
                                SizedBox(width: 8),
                                Text(
                                  'Add Inventory Item',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                              onPressed: () => Navigator.pop(dialogCtx),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 16),

                        // Item Name
                        const Text('Item Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            hintText: 'e.g. Mozzarella Cheese',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please enter item name' : null,
                        ),
                        const SizedBox(height: 14),

                        // Unit & Quantity Row
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Unit of Measure', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    value: commonUnits.contains(unitCtrl.text) ? unitCtrl.text : 'kg',
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    items: commonUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => unitCtrl.text = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Initial Stock Quantity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: qtyCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: InputDecoration(
                                      hintText: 'e.g. 25.5',
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) return 'Enter quantity';
                                      if (double.tryParse(val) == null) return 'Invalid number';
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Low Stock Alert Threshold
                        const Text('Min Low-Stock Alert Level', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: minQtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            hintText: 'e.g. 5.0 (Alert triggers below this)',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) return 'Enter min alert level';
                            if (double.tryParse(val) == null) return 'Invalid number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // Expiry Date (Optional)
                        const Text('Expiry Date (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () async {
                            DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now().add(const Duration(days: 30)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                            );
                            if (picked != null) {
                              setModalState(() => selectedExpiry = picked);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectedExpiry == null
                                      ? 'Select Expiry Date...'
                                      : '${selectedExpiry!.year}-${selectedExpiry!.month.toString().padLeft(2, '0')}-${selectedExpiry!.day.toString().padLeft(2, '0')}',
                                  style: TextStyle(
                                    color: selectedExpiry == null ? Colors.grey : Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (formKey.currentState!.validate()) {
                                      setModalState(() => isSubmitting = true);
                                      try {
                                        String name = nameCtrl.text.trim();
                                        String unit = unitCtrl.text.trim();
                                        double qty = double.parse(qtyCtrl.text.trim());
                                        double minQty = double.parse(minQtyCtrl.text.trim());
                                        String? expStr = selectedExpiry != null
                                            ? '${selectedExpiry!.year}-${selectedExpiry!.month.toString().padLeft(2, '0')}-${selectedExpiry!.day.toString().padLeft(2, '0')}'
                                            : null;

                                        await provider.addInventoryItem(
                                          name: name,
                                          unit: unit,
                                          quantity: qty,
                                          minQuantity: minQty,
                                          expiryDate: expStr,
                                        );

                                        if (context.mounted) {
                                          Navigator.pop(dialogCtx);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('✓ "$name" added to inventory!'), backgroundColor: Colors.green),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
                                          );
                                        }
                                      } finally {
                                        setModalState(() => isSubmitting = false);
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.add, color: Colors.white),
                            label: const Text('Add Item to Stock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditInventoryDialog(BuildContext context, AppProvider provider, InventoryModel item) {
    final nameCtrl = TextEditingController(text: item.name);
    final unitCtrl = TextEditingController(text: item.unit);
    final qtyCtrl = TextEditingController(text: item.quantity.toString());
    final minQtyCtrl = TextEditingController(text: item.minQuantity.toString());
    DateTime? selectedExpiry = item.expiryDate != null ? DateTime.tryParse(item.expiryDate!) : null;
    final formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              child: Container(
                width: 420,
                padding: const EdgeInsets.all(22),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Edit Inventory Item',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  tooltip: 'Delete Item',
                                  onPressed: () async {
                                    bool confirm = await showDialog(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: const Text('Delete Item?'),
                                        content: Text('Are you sure you want to delete "${item.name}" from inventory?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                        ],
                                      ),
                                    ) ?? false;

                                    if (confirm) {
                                      await provider.deleteInventoryItem(item.id);
                                      if (context.mounted) {
                                        Navigator.pop(dialogCtx);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Item "${item.name}" deleted'), backgroundColor: Colors.red),
                                        );
                                      }
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                                  onPressed: () => Navigator.pop(dialogCtx),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 16),

                        // Item Name
                        const Text('Item Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please enter item name' : null,
                        ),
                        const SizedBox(height: 14),

                        // Quantity & Unit
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Current Quantity', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: qtyCtrl,
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    validator: (val) => val == null || double.tryParse(val) == null ? 'Invalid' : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Unit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: unitCtrl,
                                    decoration: InputDecoration(
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Min Alert Level
                        const Text('Min Low-Stock Alert Level', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: minQtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => val == null || double.tryParse(val) == null ? 'Invalid' : null,
                        ),
                        const SizedBox(height: 24),

                        // Update Button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: isSubmitting
                                ? null
                                : () async {
                                    if (formKey.currentState!.validate()) {
                                      setModalState(() => isSubmitting = true);
                                      try {
                                        await provider.updateInventoryItem(
                                          item.id,
                                          name: nameCtrl.text.trim(),
                                          unit: unitCtrl.text.trim(),
                                          quantity: double.parse(qtyCtrl.text.trim()),
                                          minQuantity: double.parse(minQtyCtrl.text.trim()),
                                          expiryDate: selectedExpiry != null
                                              ? '${selectedExpiry!.year}-${selectedExpiry!.month.toString().padLeft(2, '0')}-${selectedExpiry!.day.toString().padLeft(2, '0')}'
                                              : null,
                                        );

                                        if (context.mounted) {
                                          Navigator.pop(dialogCtx);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('✓ Inventory item updated!'), backgroundColor: Colors.green),
                                          );
                                        }
                                      } catch (e) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Update failed: $e'), backgroundColor: Colors.red),
                                          );
                                        }
                                      } finally {
                                        setModalState(() => isSubmitting = false);
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.check, color: Colors.white),
                            label: const Text('Update Inventory', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    List<InventoryModel> filteredList = provider.inventory.where((inv) {
      bool matchesSearch = inv.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          inv.unit.toLowerCase().contains(_searchQuery.toLowerCase());
      bool isLowStock = inv.quantity <= inv.minQuantity;

      if (!matchesSearch) return false;
      if (_selectedFilter == 'low_stock') return isLowStock;
      if (_selectedFilter == 'in_stock') return !isLowStock;
      return true;
    }).toList();

    int totalItems = provider.inventory.length;
    int lowStockCount = provider.inventory.where((i) => i.quantity <= i.minQuantity).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddInventoryDialog(context, provider),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Top Header Summary Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,

                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _statusBadge('Total Items ($totalItems)', Colors.blue.shade700, Colors.blue.shade50),
                        const SizedBox(width: 8),
                        _statusBadge('Low Stock ($lowStockCount)', Colors.red.shade700, Colors.red.shade50),
                      ],
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _showAddInventoryDialog(context, provider),
                      icon: const Icon(Icons.add, size: 18, color: Colors.white),
                      label: const Text('+ Add Stock Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Search & Filter Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search raw materials...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      selected: _selectedFilter == 'all',
                      label: const Text('All'),
                      onSelected: (_) => setState(() => _selectedFilter = 'all'),
                      selectedColor: Colors.deepOrange.shade100,
                    ),
                    const SizedBox(width: 6),
                    FilterChip(
                      selected: _selectedFilter == 'low_stock',
                      label: const Text('⚠️ Low Stock'),
                      onSelected: (_) => setState(() => _selectedFilter = 'low_stock'),
                      selectedColor: Colors.red.shade100,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),


          // Inventory Grid / List
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isNotEmpty ? 'No inventory items match search.' : 'No raw materials added to stock.',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                          onPressed: () => _showAddInventoryDialog(context, provider),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Add Your First Stock Item', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: constraints.maxWidth > 600 ? 400 : constraints.maxWidth,
                          mainAxisExtent: 110,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          final inv = filteredList[index];
                          bool isLowStock = inv.quantity <= inv.minQuantity;

                          return Card(
                            elevation: 1,
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isLowStock ? Colors.red.shade300 : Colors.grey.shade200,
                                width: isLowStock ? 1.5 : 1.0,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => _showEditInventoryDialog(context, provider, inv),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isLowStock ? Colors.red.shade50 : Colors.blue.shade50,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isLowStock ? Icons.warning_amber_rounded : Icons.inventory_2,
                                        color: isLowStock ? Colors.red.shade700 : Colors.blue.shade700,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            inv.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Low Stock Alert: ${inv.minQuantity} ${inv.unit}',
                                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                                          ),
                                          if (inv.expiryDate != null)
                                            Text(
                                              'Exp: ${inv.expiryDate}',
                                              style: TextStyle(fontSize: 11, color: Colors.orange.shade800, fontWeight: FontWeight.w500),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${inv.quantity} ${inv.unit}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                            color: isLowStock ? Colors.red.shade700 : Colors.green.shade800,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(Icons.edit, size: 18, color: Colors.grey),
                                          onPressed: () => _showEditInventoryDialog(context, provider, inv),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(String text, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

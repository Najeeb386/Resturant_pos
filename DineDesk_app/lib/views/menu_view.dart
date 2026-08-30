import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class MenuView extends StatelessWidget {
  const MenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Menu Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _showAddEditItemDialog(context, provider),
      ),
      body: provider.menuItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu, size: 48, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('No menu items created yet.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text('Click "Add Menu Item" below to create your first dish!', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.menuItems.length,
              itemBuilder: (context, index) {
                final item = provider.menuItems[index];
                bool hasVars = item.variants.isNotEmpty;

                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    onTap: () => _showAddEditItemDialog(context, provider, itemToEdit: item),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 44,
                        height: 44,
                        color: Colors.deepOrange.shade50,
                        child: item.image != null && item.image!.isNotEmpty
                            ? Image.network(
                                ApiService.getImageUrl(item.image),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Center(child: Text('🍽️', style: TextStyle(fontSize: 20))),
                              )
                            : const Center(child: Text('🍽️', style: TextStyle(fontSize: 20))),
                      ),
                    ),
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      hasVars
                          ? 'Sizes: ${item.variants.map((v) => v.name).join(", ")}'
                          : 'Stock: ${item.stockQuantity}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${provider.currencySymbol} ${item.price.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.deepOrange),
                            ),
                            if (hasVars)
                              Text(
                                '${item.variants.length} Sizes',
                                style: TextStyle(fontSize: 10, color: Colors.purple.shade700, fontWeight: FontWeight.bold),
                              )
                          ],
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.edit, size: 18, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showAddEditItemDialog(BuildContext context, AppProvider provider, {MenuItem? itemToEdit}) {
    final bool isEdit = itemToEdit != null;
    final nameCtrl = TextEditingController(text: itemToEdit?.name ?? '');
    final priceCtrl = TextEditingController(text: itemToEdit?.price.toString() ?? '');
    final stockCtrl = TextEditingController(text: itemToEdit?.stockQuantity.toString() ?? '50');
    final descCtrl = TextEditingController(text: itemToEdit?.description ?? '');
    final imageCtrl = TextEditingController(text: itemToEdit?.image ?? '');

    int selectedCatId = provider.categories.isNotEmpty ? provider.categories.first.id : 1;
    if (isEdit && itemToEdit.categoryId > 0) {
      selectedCatId = itemToEdit.categoryId;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(isEdit ? Icons.edit : Icons.add_circle, color: Colors.deepOrange),
            const SizedBox(width: 8),
            Text(isEdit ? 'Edit Menu Item' : 'Add New Menu Item', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Dish Item Name *',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),

              if (provider.categories.isNotEmpty) ...[
                DropdownButtonFormField<int>(
                  value: selectedCatId,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: provider.categories.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) selectedCatId = val;
                  },
                ),
                const SizedBox(height: 12),
              ],

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Price (${provider.currencySymbol}) *',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Stock Qty *',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                controller: imageCtrl,
                decoration: InputDecoration(
                  labelText: 'Image Path / URL (Optional)',
                  hintText: 'restaurants/1/menu/pizza.jpg',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final String name = nameCtrl.text.trim();
              final double price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
              final int stock = int.tryParse(stockCtrl.text.trim()) ?? 0;

              if (name.isEmpty || price <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please provide item name and valid price'), backgroundColor: Colors.amber),
                );
                return;
              }

              if (isEdit) {
                MenuItem updated = MenuItem(
                  id: itemToEdit.id,
                  categoryId: selectedCatId,
                  name: name,
                  price: price,
                  stockQuantity: stock,
                  image: imageCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  variants: itemToEdit.variants,
                );
                provider.updateMenuItem(updated);
              } else {
                MenuItem newItem = MenuItem(
                  id: DateTime.now().millisecondsSinceEpoch,
                  categoryId: selectedCatId,
                  name: name,
                  price: price,
                  stockQuantity: stock,
                  image: imageCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  variants: [],
                );
                provider.addMenuItem(newItem);
              }

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isEdit ? '✓ Item updated successfully!' : '✓ New menu item created!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(isEdit ? 'Update Item' : 'Create Item', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

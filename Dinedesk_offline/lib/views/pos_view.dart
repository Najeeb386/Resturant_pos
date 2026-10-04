import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/printer_service.dart';

class PosView extends StatelessWidget {
  const PosView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth >= 768;

        return Scaffold(
          body: isWide
              ? Row(
                  children: [
                    Expanded(flex: 6, child: _buildMenuSection(context, provider)),
                    VerticalDivider(width: 1, color: Colors.grey.shade200),
                    Expanded(flex: 4, child: _buildCartSection(context, provider)),
                  ],
                )
              : Column(
                  children: [
                    Expanded(child: _buildMenuSection(context, provider)),
                    if (provider.cart.isNotEmpty || provider.drafts.isNotEmpty)
                      _buildMobileCartBar(context, provider),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildMenuSection(BuildContext context, AppProvider provider) {
    List<MenuItem> filteredItems = provider.menuItems.where((item) {
      bool catMatch = provider.selectedCategory == 'All' ||
          provider.categories.any((c) => c.name == provider.selectedCategory && c.id == item.categoryId);
      bool searchMatch = item.name.toLowerCase().contains(provider.searchQuery.toLowerCase());
      return catMatch && searchMatch;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: provider.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search menu items...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),

          // Categories horizontal scroll
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _categoryChip(context, provider, 'All'),
                ...provider.categories.map((c) => _categoryChip(context, provider, c.name)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Products Grid (Fixed Aspect Ratio to 0.70 to prevent pixel overflow)
          Expanded(
            child: filteredItems.isEmpty
                ? const Center(child: Text('No menu items found.', style: TextStyle(color: Colors.grey)))
                : GridView.builder(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 180,
                      childAspectRatio: 0.70,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      bool hasVars = item.variants.isNotEmpty;
                      bool isOutOfStock = item.stockQuantity <= 0;
                      bool isLowStock = item.stockQuantity > 0 && item.stockQuantity <= 5;

                      return Card(
                        elevation: isOutOfStock ? 0 : 0.5,
                        color: isOutOfStock ? Colors.grey.shade100 : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: isOutOfStock ? Colors.grey.shade300 : Colors.grey.shade200),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  if (isOutOfStock) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${item.name} is currently out of stock!'),
                                        backgroundColor: Colors.red.shade700,
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                    return;
                                  }

                                  if (hasVars) {
                                    _showSizeSelectorModal(context, provider, item);
                                  } else {
                                    bool success = provider.addToCart(item);
                                    if (!success) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Cannot add more ${item.name}. Maximum available stock is ${item.stockQuantity}.'),
                                          backgroundColor: Colors.amber.shade900,
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Opacity(
                                        opacity: isOutOfStock ? 0.35 : 1.0,
                                        child: item.image != null && item.image!.isNotEmpty
                                            ? ClipRRect(
                                                borderRadius: BorderRadius.circular(8),
                                                child: Image.network(
                                                  ApiService.getImageUrl(item.image),
                                                  height: 48,
                                                  width: 48,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (context, error, stackTrace) => const Text('🍽️', style: TextStyle(fontSize: 32)),
                                                ),
                                              )
                                            : const Text('🍽️', style: TextStyle(fontSize: 32)),
                                      ),
                                      Text(
                                        item.name,
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: isOutOfStock ? Colors.grey.shade500 : Colors.black87,
                                        ),
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            hasVars ? 'Rs ${item.price.toStringAsFixed(0)}+' : 'Rs ${item.price.toStringAsFixed(0)}',
                                            style: isOutOfStock 
                                                ? TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade400, decoration: TextDecoration.lineThrough, fontSize: 12)
                                                : const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange, fontSize: 13),
                                          ),
                                          if (hasVars)
                                            Container(
                                              margin: const EdgeInsets.only(top: 2),
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                              decoration: BoxDecoration(
                                                color: isOutOfStock ? Colors.grey.shade200 : Colors.purple.shade50,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${item.variants.length} Sizes',
                                                style: TextStyle(
                                                  fontSize: 9, 
                                                  fontWeight: FontWeight.bold, 
                                                  color: isOutOfStock ? Colors.grey.shade600 : Colors.purple.shade800,
                                                ),
                                              ),
                                            ),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Stock Badge Top Right
                            Positioned(
                              top: 6,
                              right: 6,
                              child: IgnorePointer(
                                child: isOutOfStock
                                    ? Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade600,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Text(
                                          'OUT OF STOCK',
                                          style: TextStyle(color: Colors.white, fontSize: 7.5, fontWeight: FontWeight.w900),
                                        ),
                                      )
                                    : Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: isLowStock ? Colors.amber.shade300 : Colors.green.shade200),
                                        ),
                                        child: Text(
                                          'Stock: ${item.stockQuantity}',
                                          style: TextStyle(
                                            color: isLowStock ? Colors.amber.shade900 : Colors.green.shade800,
                                            fontSize: 8,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(BuildContext context, AppProvider provider, String label) {
    bool isSelected = provider.selectedCategory == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) => provider.setSelectedCategory(label),
        selectedColor: Colors.deepOrange,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
        backgroundColor: Colors.grey.shade100,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide.none),
      ),
    );
  }

  Widget _buildCartSection(BuildContext context, AppProvider provider) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.shopping_cart_outlined, color: Color(0xFFBA3C13), size: 22),
                  SizedBox(width: 8),
                  Text('Current Order', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF111827))),
                ],
              ),
              Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.drafts.isNotEmpty ? const Color(0xFF8B5CF6) : const Color(0xFFF3E8FF),
                      foregroundColor: provider.drafts.isNotEmpty ? Colors.white : const Color(0xFF6B21A8),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Color(0xFFD8B4FE)),
                      ),
                    ),
                    onPressed: () => _showDraftsModal(context, provider),
                    icon: const Icon(Icons.bookmark_outline, size: 14),
                    label: Text('Drafts (${provider.drafts.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBA3C13),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${provider.cart.length} items',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 12),

          // Scrollable area for order options, cart items, totals, payment methods, cash input
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Name (Optional) Field
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CUSTOMER NAME (OPTIONAL)',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        key: ValueKey('customer_name_${provider.cartResetVersion}'),
                        initialValue: provider.customerName,
                        decoration: InputDecoration(
                          hintText: provider.orderType == 'dine_in' && provider.selectedTableId != null
                              ? 'Table ${provider.selectedTableId} (Dine-In)'
                              : 'Customer Name (Optional)',
                          hintStyle: const TextStyle(fontSize: 12),
                          isDense: true,
                          prefixIcon: const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                        onChanged: (val) => provider.setCustomerInfo(name: val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Order Type selection (Takeaway, Dine In, Delivery)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ORDER TYPE',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _orderTypeBtn(provider, 'takeaway', 'Takeaway'),
                          const SizedBox(width: 6),
                          _orderTypeBtn(provider, 'dine_in', 'Dine In'),
                          const SizedBox(width: 6),
                          _orderTypeBtn(provider, 'delivery', 'Delivery'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Dine In Table Sub-Bar (Desktop Grid Modal vs Android Searchable Dropdown)
                  if (provider.orderType == 'dine_in')
                    _buildTableSelectorWidget(context, provider, MediaQuery.of(context).size.width >= 768),

                  // Delivery Fields (Phone, Address, Rider Name, Delivery Fee)
                  if (provider.orderType == 'delivery') ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: TextFormField(
                        key: ValueKey('customer_phone_${provider.cartResetVersion}'),
                        initialValue: provider.customerPhone,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: 'Customer Phone (e.g. 03001234567)',
                          hintStyle: const TextStyle(fontSize: 12),
                          isDense: true,
                          prefixIcon: const Icon(Icons.phone_outlined, size: 18, color: Colors.deepOrange),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                        onChanged: (val) => provider.setCustomerInfo(phone: val),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: TextFormField(
                        key: ValueKey('delivery_address_${provider.cartResetVersion}'),
                        initialValue: provider.deliveryAddress,
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: 'Delivery Address (Full Address)',
                          hintStyle: const TextStyle(fontSize: 12),
                          isDense: true,
                          prefixIcon: const Icon(Icons.location_on_outlined, size: 18, color: Colors.deepOrange),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                        onChanged: (val) => provider.setCustomerInfo(address: val),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: TextFormField(
                              key: ValueKey('rider_name_${provider.cartResetVersion}'),
                              initialValue: provider.riderName,
                              decoration: InputDecoration(
                                hintText: 'Rider Name',
                                hintStyle: const TextStyle(fontSize: 12),
                                isDense: true,
                                prefixIcon: const Icon(Icons.two_wheeler, size: 18, color: Colors.deepOrange),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                              ),
                              onChanged: (val) => provider.setRiderName(val),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: TextFormField(
                              key: ValueKey('delivery_fee_${provider.cartResetVersion}'),
                              initialValue: provider.deliveryFee > 0 ? provider.deliveryFee.toString() : '',
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: InputDecoration(
                                hintText: 'Delivery Fee',
                                hintStyle: const TextStyle(fontSize: 12),
                                isDense: true,
                                prefixText: 'Rs ',
                                prefixIcon: const Icon(Icons.local_shipping_outlined, size: 18, color: Colors.deepOrange),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                              ),
                              onChanged: (val) => provider.setCustomerInfo(fee: double.tryParse(val) ?? 0.0),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Cart Items List
                  provider.cart.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('No items in cart', style: TextStyle(color: Colors.grey, fontSize: 13))),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.cart.length,
                          itemBuilder: (context, index) {
                            final item = provider.cart[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF111827))),
                                        const SizedBox(height: 2),
                                        Text('${provider.currencySymbol}${item.price.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFFBA3C13), fontWeight: FontWeight.w600, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(4),
                                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                        onPressed: () => provider.updateCartQty(item.cartKey, -1),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        constraints: const BoxConstraints(),
                                        padding: const EdgeInsets.all(4),
                                        icon: const Icon(Icons.add, size: 18, color: Color(0xFFBA3C13)),
                                        onPressed: () {
                                          bool success = provider.updateCartQty(item.cartKey, 1);
                                          if (!success) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('Stock limit reached! Cannot add more.'),
                                                backgroundColor: Colors.amber,
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                  const Divider(height: 24),

                  // Extra Charges & Discount Inputs Row
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        // Extra Charges Field
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'EXTRA CHARGES (RS)',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                key: ValueKey('extra_charges_${provider.cartResetVersion}'),
                                initialValue: provider.extraCharges > 0 ? provider.extraCharges.toString() : '',
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  hintText: '0.00',
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                ),
                                onChanged: (val) => provider.setExtraCharges(double.tryParse(val) ?? 0.0),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Discount Field
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'DISCOUNT',
                                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5),
                                  ),
                                  InkWell(
                                    onTap: () => provider.setDiscount(provider.discountType == 'fixed' ? 'percentage' : 'fixed', provider.discountValue),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF8B5CF6),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        provider.discountType == 'percentage' ? '%' : 'Rs',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                key: ValueKey('discount_${provider.cartResetVersion}'),
                                initialValue: provider.discountValue > 0 ? provider.discountValue.toString() : '',
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  hintText: '0.00',
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                                ),
                                onChanged: (val) => provider.setDiscount(provider.discountType, double.tryParse(val) ?? 0.0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Totals Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                      Text('${provider.currencySymbol}${provider.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tax (${provider.taxPercentage.toStringAsFixed(2)}%)', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                      Text('${provider.currencySymbol}${provider.tax.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                  if (provider.extraCharges > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Extra Charges', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                        Text('${provider.currencySymbol}${provider.extraCharges.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ],
                  if (provider.discountAmount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Discount (${provider.discountType == 'percentage' ? '${provider.discountValue}%' : 'Fixed'})', style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.bold)),
                        Text('-${provider.currencySymbol}${provider.discountAmount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
                      Text('${provider.currencySymbol}${provider.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Draft Action Buttons Row (Open Bill & KOT)
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: provider.cart.isEmpty
                                ? null
                                : () async {
                                    await provider.saveAsDraft();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('✓ Open Bill saved as Draft!'),
                                          backgroundColor: Colors.purple,
                                        ),
                                      );
                                    }
                                  },
                            child: const Text(
                              'Save as Draft (Open Bill)',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF374151)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: provider.cart.isEmpty
                                ? null
                                : () async {
                                    OrderModel draftKotOrder = await provider.saveAsDraft();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('✓ Draft saved & KOT printing...'),
                                          backgroundColor: Colors.purple,
                                        ),
                                      );
                                      PrinterService.showPrintPreview(context, draftKotOrder, provider);
                                    }
                                  },
                            child: const Text(
                              'Save Draft & Print KOT',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Defined Payment Methods Selector
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PAYMENT METHOD',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: provider.availablePaymentMethods.map((method) {
                              bool isSelected = provider.paymentMethod == method;
                              IconData icon;
                              if (method.toLowerCase().contains('cash')) {
                                icon = Icons.payments_outlined;
                              } else if (method.toLowerCase().contains('card')) {
                                icon = Icons.credit_card;
                              } else if (method.toLowerCase().contains('online')) {
                                icon = Icons.language;
                              } else {
                                icon = Icons.account_balance_wallet_outlined;
                              }

                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: ChoiceChip(
                                  selected: isSelected,
                                  showCheckmark: false,
                                  avatar: Icon(icon, size: 14, color: isSelected ? const Color(0xFF0284C7) : Colors.grey.shade600),
                                  label: Text(
                                    method,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? const Color(0xFF0369A1) : const Color(0xFF374151),
                                    ),
                                  ),
                                  selectedColor: const Color(0xFFE0F2FE),
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    side: BorderSide(
                                      color: isSelected ? const Color(0xFF0284C7) : Colors.grey.shade300,
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  onSelected: (_) => provider.setPaymentMethod(method),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Cash Received & Return Change Container (With Quick Cash Chips)
                  if (provider.paymentMethod.toLowerCase().contains('cash'))
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.payments, size: 14, color: Color(0xFF047857)),
                                  SizedBox(width: 4),
                                  Text(
                                    'CASH RECEIVED & CHANGE',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857), letterSpacing: 0.5),
                                  ),
                                ],
                              ),
                              if (provider.cashReceived > 0)
                                InkWell(
                                  onTap: () => provider.setCashReceived(0.0),
                                  child: const Text('Clear', style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            key: ValueKey('cash_received_${provider.cartResetVersion}'),
                            initialValue: provider.cashReceived > 0 ? provider.cashReceived.toStringAsFixed(0) : '',
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            decoration: InputDecoration(
                              hintText: 'Rs Amount paid (e.g. ${provider.total.toStringAsFixed(0)})',
                              hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
                              isDense: true,
                              prefixText: 'Rs ',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFA7F3D0))),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFA7F3D0))),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5)),
                            ),
                            onChanged: (val) {
                              provider.setCashReceived(double.tryParse(val) ?? 0.0);
                            },
                          ),
                          const SizedBox(height: 8),

                          // Quick Cash Chips (Exact, Rs500, Rs1000, Rs5000)
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _quickCashChip('Exact', provider.total, provider),
                                const SizedBox(width: 6),
                                _quickCashChip('Rs500', 500.0, provider),
                                const SizedBox(width: 6),
                                _quickCashChip('Rs1000', 1000.0, provider),
                                const SizedBox(width: 6),
                                _quickCashChip('Rs5000', 5000.0, provider),
                              ],
                            ),
                          ),

                          if (provider.cashReceived > 0) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: provider.cashReceived >= provider.total ? const Color(0xFF047857) : Colors.amber.shade900,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    provider.cashReceived >= provider.total ? 'Return Change:' : 'Remaining Due:',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                  Text(
                                    provider.cashReceived >= provider.total
                                        ? '${provider.currencySymbol} ${(provider.cashReceived - provider.total).toStringAsFixed(2)}'
                                        : '${provider.currencySymbol} ${(provider.total - provider.cashReceived).toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Big Orange Checkout Button (Matching Image 3)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5722),
                disabledBackgroundColor: Colors.grey.shade300,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: provider.cart.isEmpty
                  ? null
                  : () async {
                      if (provider.orderType == 'dine_in' && provider.selectedTableId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select a Table for Dine-In order'), backgroundColor: Colors.amber),
                        );
                        return;
                      }
                      try {
                        var order = await provider.submitOrder();
                        String orderIdShort = order.displayOrderNum;
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Order #$orderIdShort completed successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          _showPrintOptionsDialog(context, order, provider);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Order failed: $e'), backgroundColor: Colors.red),
                          );
                        }
                      }
                    },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Pay Now', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text(
                    '${provider.currencySymbol} ${provider.total.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickCashChip(String label, double amount, AppProvider provider) {
    bool isSelected = (provider.cashReceived - amount).abs() < 0.01;
    return InkWell(
      onTap: () => provider.setCashReceived(amount),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF059669) : const Color(0xFFD1FAE5),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : const Color(0xFF065F46),
          ),
        ),
      ),
    );
  }

  Widget _orderTypeBtn(AppProvider provider, String type, String label) {
    bool isSelected = provider.orderType == type;
    return Expanded(
      child: Material(
        color: isSelected ? const Color(0xFFBA3C13) : const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => provider.setOrderType(type),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF374151),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileCartBar(BuildContext context, AppProvider provider) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.grey.shade900,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${provider.cart.length} item(s)', style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text('Rs ${provider.total.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          Row(
            children: [
              if (provider.drafts.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.bookmark, color: Colors.purpleAccent),
                  onPressed: () => _showDraftsModal(context, provider),
                ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (modalContext) => Consumer<AppProvider>(
                      builder: (modalContext, modalProvider, child) => SizedBox(
                        height: MediaQuery.of(modalContext).size.height * 0.85,
                        child: _buildCartSection(modalContext, modalProvider),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                label: const Text('View Cart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _showSizeSelectorModal(BuildContext context, AppProvider provider, MenuItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(item.name, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please select a size:', style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 12),
            ...item.variants.map((v) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: Text('Rs ${v.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                    onTap: () {
                      bool success = provider.addVariantToCart(item, v);
                      if (!success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Cannot add more ${item.name} (${v.name}). Maximum stock available is ${item.stockQuantity}.'),
                            backgroundColor: Colors.amber.shade900,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    },
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _showDraftsModal(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.bookmark, color: Colors.deepOrange),
                      SizedBox(width: 8),
                      Text('Saved Draft Bills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 12),

              provider.drafts.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('No active draft bills saved.', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ),
                    )
                  : Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: provider.drafts.length,
                        itemBuilder: (context, index) {
                          final draft = provider.drafts[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                              onTap: () {
                                provider.loadDraft(draft);
                                Navigator.pop(ctx);
                              },
                              title: Text(
                                draft.customerName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              subtitle: Text(
                                '${draft.items.length} item(s) • ${provider.currencySymbol} ${draft.total.toStringAsFixed(2)}',
                                style: TextStyle(color: Colors.deepOrange.shade800, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.file_upload_outlined, color: Colors.blue, size: 22),
                                    tooltip: 'Load Draft to POS',
                                    onPressed: () {
                                      provider.loadDraft(draft);
                                      Navigator.pop(ctx);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
                                    tooltip: 'Delete Draft',
                                    onPressed: () => provider.deleteDraft(draft.localId),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPrintOptionsDialog(BuildContext context, OrderModel order, AppProvider provider) {
    PrinterService.showPrintPreview(context, order, provider);
  }
  Widget _buildTableSelectorWidget(BuildContext context, AppProvider provider, bool isDesktop) {
    TableModel? selectedTable;
    if (provider.selectedTableId != null) {
      try {
        selectedTable = provider.tables.firstWhere((t) => t.id == provider.selectedTableId);
      } catch (_) {}
    }

    bool isTableSelected = provider.selectedTableId != null;

    String tableTitle = selectedTable != null 
        ? 'Table ${selectedTable.cleanNumber}' 
        : (isTableSelected ? 'Table ${provider.selectedTableId}' : 'Select Table');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFED7AA), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'DINING TABLE',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF9A3412), letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  tableTitle,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF431407)),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Print KOT Button (Solid Purple) - Only visible when a table IS selected
              if (isTableSelected) ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: provider.cart.isEmpty ? null : () async {
                    OrderModel kotOrder = await provider.saveAsDraft();
                    if (context.mounted) {
                      PrinterService.showPrintPreview(context, kotOrder, provider);
                    }
                  },
                  icon: const Icon(Icons.print, size: 14),
                  label: const Text('Print KOT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 6),
              ],

              // Change Table / Select Table Button (Outlined)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF374151),
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () {
                  if (isDesktop) {
                    _showDesktopTableModal(context, provider);
                  } else {
                    _showMobileSearchableTableBottomSheet(context, provider);
                  }
                },
                child: Text(isTableSelected ? 'Change Table' : 'Select Table', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDesktopTableModal(BuildContext context, AppProvider provider) {
    String filterStatus = 'all';
    String searchQuery = '';

    showDialog(
      context: context,
      builder: (modalCtx) => StatefulBuilder(
        builder: (context, setModalState) {
          List<TableModel> filteredTables = provider.tables.where((t) {
            bool matchesStatus = filterStatus == 'all' || t.status.toLowerCase() == filterStatus.toLowerCase();
            bool matchesSearch = searchQuery.isEmpty || t.tableNumber.toLowerCase().contains(searchQuery.toLowerCase());
            return matchesStatus && matchesSearch;
          }).toList();

          int availableCount = provider.tables.where((t) => t.status == 'available').length;
          int occupiedCount = provider.tables.where((t) => t.status == 'occupied').length;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: Colors.white,
            child: Container(
              width: 680,
              height: 520,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.table_restaurant, color: Colors.deepOrange, size: 22),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Dine-In Table',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              Text(
                                '${provider.tables.length} Total Tables • $availableCount Available • $occupiedCount Occupied',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(modalCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),

                  // Search Bar & Filter Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (val) => setModalState(() => searchQuery = val),
                          decoration: InputDecoration(
                            hintText: 'Search table number...',
                            hintStyle: const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(Icons.search, size: 18, color: Colors.grey),
                            isDense: true,
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Wrap(
                        spacing: 6,
                        children: [
                          _desktopFilterChip(setModalState, 'all', 'All (${provider.tables.length})', filterStatus),
                          _desktopFilterChip(setModalState, 'available', 'Available ($availableCount)', filterStatus),
                          _desktopFilterChip(setModalState, 'occupied', 'Occupied ($occupiedCount)', filterStatus),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Table Cards Grid View (Matching Web Version)
                  Expanded(
                    child: filteredTables.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.table_restaurant_outlined, size: 48, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('No tables match your search.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                              ],
                            ),
                          )
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 150,
                              childAspectRatio: 0.95,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: filteredTables.length,
                            itemBuilder: (context, index) {
                              final table = filteredTables[index];
                              bool isSelected = provider.selectedTableId == table.id;

                              Color statusColor = Colors.green;
                              Color bgStatusColor = Colors.green.shade50;
                              if (table.status == 'occupied') {
                                statusColor = Colors.red;
                                bgStatusColor = Colors.red.shade50;
                              } else if (table.status == 'reserved') {
                                statusColor = Colors.blue;
                                bgStatusColor = Colors.blue.shade50;
                              } else if (table.status == 'cleaning') {
                                statusColor = Colors.amber.shade800;
                                bgStatusColor = Colors.white;
                              }

                              return Card(
                                elevation: isSelected ? 3 : 0.5,
                                color: Colors.white,
                                surfaceTintColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(
                                    color: isSelected ? Colors.deepOrange : Colors.grey.shade200,
                                    width: isSelected ? 2.0 : 1.0,
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    provider.setSelectedTableId(table.id);
                                    Navigator.pop(modalCtx);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Icon(
                                              Icons.table_restaurant,
                                              size: 20,
                                              color: isSelected ? Colors.deepOrange : Colors.grey.shade700,
                                            ),
                                            if (isSelected)
                                              const Icon(Icons.check_circle, size: 18, color: Colors.deepOrange)
                                            else
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                                decoration: BoxDecoration(
                                                  color: bgStatusColor,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  table.status.toUpperCase(),
                                                  style: TextStyle(
                                                    fontSize: 8,
                                                    fontWeight: FontWeight.bold,
                                                    color: statusColor,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        Text(
                                          'Table ${table.cleanNumber}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: isSelected ? Colors.deepOrange.shade900 : Colors.black87,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.person, size: 12, color: Colors.grey),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${table.capacity} Seats',
                                              style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _desktopFilterChip(StateSetter setModalState, String statusKey, String label, String currentStatus) {
    bool isSelected = currentStatus == statusKey;
    return InkWell(
      onTap: () => setModalState(() {}),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  void _showMobileSearchableTableBottomSheet(BuildContext context, AppProvider provider) {
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) {
          List<TableModel> filteredTables = provider.tables.where((t) {
            return searchQuery.isEmpty || t.tableNumber.toLowerCase().contains(searchQuery.toLowerCase());
          }).toList();

          return Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(bottomSheetCtx).viewInsets.bottom,
              top: 16,
              left: 16,
              right: 16,
            ),
            child: SizedBox(
              height: MediaQuery.of(bottomSheetCtx).size.height * 0.65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle indicator bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.table_restaurant, color: Colors.deepOrange),
                          SizedBox(width: 8),
                          Text('Select Dine-In Table', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                        onPressed: () => Navigator.pop(bottomSheetCtx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Real Search Bar Input
                  TextField(
                    autofocus: true,
                    onChanged: (val) => setSheetState(() => searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search table number (e.g. T01, 2)...',
                      hintStyle: const TextStyle(fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: Colors.deepOrange),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () => setSheetState(() => searchQuery = ''),
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Clear selection option
                  if (provider.selectedTableId != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: InkWell(
                        onTap: () {
                          provider.setSelectedTableId(null);
                          Navigator.pop(bottomSheetCtx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF0F0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.remove_circle_outline, color: Colors.red, size: 16),
                              SizedBox(width: 6),
                              Text('Clear Selected Table', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Filtered Tables List
                  Expanded(
                    child: filteredTables.isEmpty
                        ? Center(
                            child: Text(
                              'No table found matching "$searchQuery"',
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredTables.length,
                            itemBuilder: (context, index) {
                              final table = filteredTables[index];
                              bool isSelected = provider.selectedTableId == table.id;

                              Color statusColor = table.status == 'occupied'
                                  ? Colors.red
                                  : (table.status == 'reserved' ? Colors.blue : Colors.green);

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: isSelected ? Colors.deepOrange : Colors.grey.shade200,
                                      width: isSelected ? 1.5 : 1.0,
                                    ),
                                  ),
                                  tileColor: Colors.white,
                                  leading: CircleAvatar(
                                    backgroundColor: isSelected ? Colors.deepOrange : Colors.grey.shade100,
                                    child: Icon(
                                      Icons.table_restaurant,
                                      color: isSelected ? Colors.white : Colors.grey.shade700,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    'Table ${table.cleanNumber}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? Colors.deepOrange.shade900 : Colors.black87,
                                    ),
                                  ),
                                  subtitle: Text('${table.capacity} Seats'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: statusColor.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          table.status.toUpperCase(),
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        const SizedBox(width: 8),
                                        const Icon(Icons.check_circle, color: Colors.deepOrange, size: 20),
                                      ],
                                    ],
                                  ),
                                  onTap: () {
                                    provider.setSelectedTableId(table.id);
                                    Navigator.pop(bottomSheetCtx);
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCloseRegisterDialog(BuildContext context, AppProvider provider) {
    TextEditingController actualCashController = TextEditingController();
    TextEditingController notesController = TextEditingController();

    DateTime todayBizDate = provider.getBusinessDate();
    List<OrderModel> todayOrders = provider.orders.where((o) {
      DateTime oBizDate = provider.getBusinessDate(timestamp: o.createdAtLocal);
      return oBizDate.year == todayBizDate.year &&
          oBizDate.month == todayBizDate.month &&
          oBizDate.day == todayBizDate.day &&
          o.status.toLowerCase() != 'cancelled';
    }).toList();

    double cashSales = 0.0;
    double cardSales = 0.0;
    double otherSales = 0.0;
    int totalOrdersCount = todayOrders.length;

    for (var o in todayOrders) {
      String p = o.paymentMethod.toLowerCase();
      if (p.contains('cash')) {
        cashSales += o.total;
      } else if (p.contains('card')) {
        cardSales += o.total;
      } else {
        otherSales += o.total;
      }
    }

    double openingCash = provider.openingCash;
    double expectedCash = openingCash + cashSales;

    actualCashController.text = expectedCash.toStringAsFixed(0);

    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          double actualCash = double.tryParse(actualCashController.text) ?? 0.0;
          double difference = actualCash - expectedCash;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.point_of_sale_rounded, color: Colors.teal, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Close Day / Shift Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Business Date: $todayBizDate', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Opening Cash In Drawer:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text('Rs ${openingCash.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Cash Sales:', style: TextStyle(fontSize: 12, color: Colors.teal)),
                              Text('+ Rs ${cashSales.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.teal)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Card Sales:', style: TextStyle(fontSize: 12, color: Colors.blue)),
                              Text('Rs ${cardSales.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue)),
                            ],
                          ),
                          if (otherSales > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Other Sales:', style: TextStyle(fontSize: 12, color: Colors.purple)),
                                Text('Rs ${otherSales.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.purple)),
                              ],
                            ),
                          ],
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Expected Cash in Drawer:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                              Text('Rs ${expectedCash.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.deepOrange)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text('Total Shift Orders: $totalOrdersCount', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text('Actual Cash Counted (In Drawer)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: actualCashController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        prefixText: 'Rs ',
                        hintText: 'Enter total physical cash in drawer',
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: difference == 0
                            ? Colors.green.shade50
                            : (difference > 0 ? Colors.blue.shade50 : Colors.red.shade50),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: difference == 0
                              ? Colors.green.shade300
                              : (difference > 0 ? Colors.blue.shade300 : Colors.red.shade300),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            difference == 0
                                ? 'Cash Drawer Perfectly Balanced'
                                : (difference > 0 ? 'Cash Surplus (Over):' : 'Cash Shortage (Short):'),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              color: difference == 0
                                  ? Colors.green.shade800
                                  : (difference > 0 ? Colors.blue.shade900 : Colors.red.shade900),
                            ),
                          ),
                          Text(
                            difference == 0
                                ? 'Rs 0.00'
                                : 'Rs ${difference.abs().toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: difference == 0
                                  ? Colors.green.shade800
                                  : (difference > 0 ? Colors.blue.shade900 : Colors.red.shade900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text('Closing Notes / Comments (Optional)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 4),
                    TextField(
                      controller: notesController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'e.g. Handed over cash to manager...',
                        hintStyle: const TextStyle(fontSize: 11),
                        isDense: true,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setModalState(() => isSubmitting = true);
                        try {
                          await provider.closeBusinessDay(
                            actualCash: actualCash,
                            notes: notesController.text.trim(),
                          );
                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✓ Day / Shift closed successfully! Summary saved to database.'),
                                backgroundColor: Colors.teal,
                              ),
                            );
                          }
                        } catch (e) {
                          setModalState(() => isSubmitting = false);
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to close shift: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                icon: isSubmitting
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle_outline, size: 18),
                label: Text(isSubmitting ? 'Closing Day...' : 'Confirm & Close Day', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
}


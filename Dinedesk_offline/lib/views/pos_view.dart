import 'dart:typed_data';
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
                            InkWell(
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
                            // Stock Badge Top Right
                            Positioned(
                              top: 6,
                              right: 6,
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
                                        color: isLowStock ? Colors.amber.shade100 : Colors.green.shade50,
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
      color: Colors.grey.shade50,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Current Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade50,
                      foregroundColor: Colors.teal.shade900,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.teal.shade300),
                      ),
                    ),
                    onPressed: () => _showCloseRegisterDialog(context, provider),
                    icon: const Icon(Icons.point_of_sale_rounded, size: 16),
                    label: const Text('Close Day', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: provider.drafts.isNotEmpty ? Colors.purple : Colors.purple.shade50,
                      foregroundColor: provider.drafts.isNotEmpty ? Colors.white : Colors.purple.shade800,
                      elevation: provider.drafts.isNotEmpty ? 1 : 0,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.purple.shade300),
                      ),
                    ),
                    onPressed: () => _showDraftsModal(context, provider),
                    icon: const Icon(Icons.bookmark_outline, size: 16),
                    label: Text('Drafts (${provider.drafts.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(width: 6),
                  Chip(
                    label: Text('${provider.cart.length} items', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    backgroundColor: Colors.deepOrange,
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 10),

          // Scrollable area for order options, cart items, totals, payment methods, cash input
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order type selection (Takeaway, Dine In, Delivery)
                  Row(
                    children: [
                      _orderTypeBtn(provider, 'takeaway', 'Takeaway'),
                      const SizedBox(width: 6),
                      _orderTypeBtn(provider, 'dine_in', 'Dine In'),
                      const SizedBox(width: 6),
                      _orderTypeBtn(provider, 'delivery', 'Delivery'),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Customer Name (Optional) Field
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: TextFormField(
                      initialValue: provider.customerName,
                      decoration: InputDecoration(
                        hintText: 'Customer Name (Optional)',
                        hintStyle: const TextStyle(fontSize: 12),
                        isDense: true,
                        prefixIcon: const Icon(Icons.person_outline, size: 18, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                      ),
                      onChanged: (val) => provider.setCustomerInfo(name: val),
                    ),
                  ),

                  // Dine In Table Selector (Desktop Grid Modal vs Android Searchable Dropdown)
                  if (provider.orderType == 'dine_in')
                    _buildTableSelectorWidget(context, provider, MediaQuery.of(context).size.width >= 768),

                  // Delivery Fields (Phone, Address, Rider Name, Delivery Fee)
                  if (provider.orderType == 'delivery') ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: TextFormField(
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                        onChanged: (val) => provider.setCustomerInfo(phone: val),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: TextFormField(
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
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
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
                              initialValue: provider.riderName,
                              decoration: InputDecoration(
                                hintText: 'Rider Name',
                                hintStyle: const TextStyle(fontSize: 12),
                                isDense: true,
                                prefixIcon: const Icon(Icons.two_wheeler, size: 18, color: Colors.deepOrange),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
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
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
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
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(child: Text('No items in cart', style: TextStyle(color: Colors.grey))),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.cart.length,
                          itemBuilder: (context, index) {
                            final item = provider.cart[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        Text('Rs ${(item.price * item.qty).toStringAsFixed(2)}', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w600, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, size: 22, color: Colors.grey),
                                        onPressed: () => provider.updateCartQty(item.cartKey, -1),
                                      ),
                                      Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, size: 22, color: Colors.deepOrange),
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
                  const Divider(),

                  // Extra Charges & Discount Inputs Row
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              hintText: 'Extra Charges',
                              hintStyle: const TextStyle(fontSize: 10),
                              isDense: true,
                              prefixText: 'Rs ',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                            ),
                            onChanged: (val) => provider.setExtraCharges(double.tryParse(val) ?? 0.0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: [
                              InkWell(
                                onTap: () => provider.setDiscount(provider.discountType == 'fixed' ? 'percentage' : 'fixed', provider.discountValue),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.purple,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    provider.discountType == 'percentage' ? '%' : 'Rs',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: TextField(
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: InputDecoration(
                                    hintText: 'Discount',
                                    hintStyle: const TextStyle(fontSize: 10),
                                    isDense: true,
                                    filled: true,
                                    fillColor: Colors.white,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
                                  ),
                                  onChanged: (val) => provider.setDiscount(provider.discountType, double.tryParse(val) ?? 0.0),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Totals
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('Rs ${provider.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tax (10%)', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('Rs ${provider.tax.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  if (provider.extraCharges > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Extra Charges', style: TextStyle(color: Colors.grey, fontSize: 13)),
                        Text('Rs ${provider.extraCharges.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                  if (provider.discountAmount > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Discount (${provider.discountType == 'percentage' ? '${provider.discountValue}%' : 'Fixed'})', style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.bold)),
                        Text('-Rs ${provider.discountAmount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Rs ${provider.total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Defined Payment Methods Selector
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Payment Method', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey)),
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
                              } else {
                                icon = Icons.account_balance_wallet_outlined;
                              }

                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: ChoiceChip(
                                  selected: isSelected,
                                  showCheckmark: false,
                                  avatar: Icon(icon, size: 14, color: isSelected ? Colors.white : Colors.deepOrange),
                                  label: Text(
                                    method,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                      color: isSelected ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  selectedColor: Colors.deepOrange,
                                  backgroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    side: BorderSide(color: isSelected ? Colors.deepOrange : Colors.grey.shade300),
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

                  // Cash Received & Change Return Option (For Cash Payments)
                  if (provider.paymentMethod.toLowerCase().contains('cash'))
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.teal.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Cash Received & Return Change', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.teal)),
                              if (provider.cashReceived > 0)
                                InkWell(
                                  onTap: () => provider.setCashReceived(0.0),
                                  child: const Text('Clear', style: TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              hintText: 'Enter cash received (e.g. ${provider.total.toStringAsFixed(0)})',
                              hintStyle: const TextStyle(fontSize: 11),
                              isDense: true,
                              prefixText: 'Rs ',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.teal.shade300)),
                            ),
                            onChanged: (val) {
                              provider.setCashReceived(double.tryParse(val) ?? 0.0);
                            },
                          ),
                          if (provider.cashReceived > 0) ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: provider.cashReceived >= provider.total ? Colors.teal.shade700 : Colors.amber.shade800,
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
                                        ? 'Rs ${(provider.cashReceived - provider.total).toStringAsFixed(2)}'
                                        : 'Rs ${(provider.total - provider.cashReceived).toStringAsFixed(2)}',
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
          const SizedBox(height: 10),

          // Actions Row (Hold Draft & Pay Now)
          Builder(
            builder: (context) {
              bool isDineIn = provider.orderType == 'dine_in';
              bool isTableSelected = provider.selectedTableId != null;
              bool canHoldDraft = isDineIn && provider.cart.isNotEmpty && isTableSelected;

              return Row(
                children: [
                  if (isDineIn) ...[
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: canHoldDraft ? Colors.purple : Colors.grey.shade200,
                            foregroundColor: canHoldDraft ? Colors.white : Colors.grey.shade600,
                            elevation: canHoldDraft ? 1 : 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: !canHoldDraft
                              ? () {
                                  if (provider.cart.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('⚠️ Cart is empty. Add items first.'), backgroundColor: Colors.amber),
                                    );
                                  } else if (!isTableSelected) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('⚠️ Please select a Table for Dine-In draft bill'), backgroundColor: Colors.amber),
                                    );
                                  }
                                }
                              : () {
                                  provider.saveAsDraft();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('✓ Open Bill saved for Table ${provider.selectedTableId ?? ''} & Sent to KDS!'), backgroundColor: Colors.purple),
                                  );
                                },
                          icon: Icon(Icons.bookmark, color: canHoldDraft ? Colors.white : Colors.grey.shade500, size: 18),
                          label: Text(
                            isTableSelected ? 'Hold Table ${provider.selectedTableId}' : 'Hold Draft',
                            style: TextStyle(
                              color: canHoldDraft ? Colors.white : Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    flex: isDineIn ? 6 : 10,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                        child: const Text('Pay Now', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _orderTypeBtn(AppProvider provider, String type, String label) {
    bool isSelected = provider.orderType == type;
    return Expanded(
      child: Material(
        color: isSelected ? Colors.deepOrange : Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => provider.setOrderType(type),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isSelected ? Colors.deepOrange : Colors.grey.shade300),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey.shade700,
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
    PrintOption selectedOption = PrintOption.both;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                const Icon(Icons.print, color: Colors.deepOrange),
                const SizedBox(width: 8),
                Text('Print Order #${order.displayOrderNum}'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Select thermal printing option:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 12),
                RadioListTile<PrintOption>(
                  title: const Text('Both (Receipt + KOT)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('Prints Receipt -> Cuts Paper -> Prints KOT'),
                  value: PrintOption.both,
                  groupValue: selectedOption,
                  activeColor: Colors.deepOrange,
                  onChanged: (val) => setModalState(() => selectedOption = val!),
                ),
                RadioListTile<PrintOption>(
                  title: const Text('Receipt Only', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('Customer receipt with ESC/POS paper cut'),
                  value: PrintOption.receiptOnly,
                  groupValue: selectedOption,
                  activeColor: Colors.deepOrange,
                  onChanged: (val) => setModalState(() => selectedOption = val!),
                ),
                RadioListTile<PrintOption>(
                  title: const Text('KOT Only', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: const Text('Kitchen ticket with ESC/POS paper cut'),
                  value: PrintOption.kotOnly,
                  groupValue: selectedOption,
                  activeColor: Colors.deepOrange,
                  onChanged: (val) => setModalState(() => selectedOption = val!),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Skip Print', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  Uint8List printBytes = PrinterService.buildPrintBytes(order, provider, option: selectedOption);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Sent ${selectedOption.name.toUpperCase()} print job (${printBytes.length} bytes) with paper cut!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.print, color: Colors.white, size: 18),
                label: const Text('Print Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
  Widget _buildTableSelectorWidget(BuildContext context, AppProvider provider, bool isDesktop) {
    TableModel? selectedTable;
    if (provider.selectedTableId != null) {
      try {
        selectedTable = provider.tables.firstWhere((t) => t.id == provider.selectedTableId);
      } catch (_) {}
    }

    if (isDesktop) {
      // Desktop View: Trigger Table Modal with Table Cards Grid (Web Version style)
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showDesktopTableModal(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selectedTable != null ? Colors.deepOrange.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedTable != null ? Colors.deepOrange : Colors.deepOrange.shade200,
                width: selectedTable != null ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.table_restaurant,
                  color: selectedTable != null ? Colors.deepOrange : Colors.grey.shade600,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedTable != null ? 'Table ${selectedTable.tableNumber}' : 'Select Dine-In Table',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: selectedTable != null ? Colors.deepOrange.shade900 : Colors.grey.shade700,
                        ),
                      ),
                      Text(
                        selectedTable != null
                            ? '${selectedTable.capacity} Seats • ${selectedTable.status.toUpperCase()}'
                            : 'Click to open visual table grid layout',
                        style: TextStyle(
                          fontSize: 10,
                          color: selectedTable != null ? Colors.deepOrange.shade700 : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.grid_view_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Tables',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      // Mobile / Android View: Searchable Table Selector Dropdown
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _showMobileSearchableTableBottomSheet(context, provider),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selectedTable != null ? Colors.purple.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedTable != null ? Colors.purple : Colors.deepOrange.shade200,
                width: selectedTable != null ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  size: 18,
                  color: selectedTable != null ? Colors.purple : Colors.deepOrange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    selectedTable != null
                        ? 'Table ${selectedTable.tableNumber} (${selectedTable.capacity} Seats)'
                        : 'Search Table Number...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selectedTable != null ? FontWeight.bold : FontWeight.normal,
                      color: selectedTable != null ? Colors.purple.shade900 : Colors.grey.shade600,
                    ),
                  ),
                ),
                Icon(Icons.arrow_drop_down, color: Colors.grey.shade700),
              ],
            ),
          ),
        ),
      );
    }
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
                              color: Colors.deepOrange.shade50,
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
                                statusColor = Colors.amber;
                                bgStatusColor = Colors.amber.shade50;
                              }

                              return Card(
                                elevation: isSelected ? 3 : 0.5,
                                color: isSelected ? Colors.deepOrange.shade50 : Colors.white,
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
                                          'Table ${table.tableNumber}',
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetCtx) => StatefulBuilder(
        builder: (context, setSheetState) {
          List<TableModel> filteredTables = provider.tables.where((t) {
            return searchQuery.isEmpty || t.tableNumber.toLowerCase().contains(searchQuery.toLowerCase());
          }).toList();

          return Padding(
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
                            color: Colors.red.shade50,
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
                                  tileColor: isSelected ? Colors.deepOrange.shade50 : Colors.white,
                                  leading: CircleAvatar(
                                    backgroundColor: isSelected ? Colors.deepOrange : Colors.grey.shade100,
                                    child: Icon(
                                      Icons.table_restaurant,
                                      color: isSelected ? Colors.white : Colors.grey.shade700,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    'Table ${table.tableNumber}',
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
  void _showCloseRegisterDialog(BuildContext context, AppProvider provider) {
    TextEditingController actualCashController = TextEditingController();
    TextEditingController notesController = TextEditingController();

    String todayBizDate = provider.getBusinessDate();
    List<OrderModel> todayOrders = provider.orders.where((o) {
      String oBizDate = provider.getBusinessDate(o.createdAt);
      return oBizDate == todayBizDate && o.status.toLowerCase() != 'cancelled';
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


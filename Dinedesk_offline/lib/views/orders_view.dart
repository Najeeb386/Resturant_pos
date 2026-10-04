import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';
import '../services/printer_service.dart';

class OrdersView extends StatefulWidget {
  const OrdersView({super.key});

  @override
  State<OrdersView> createState() => _OrdersViewState();
}

class _OrdersViewState extends State<OrdersView> {
  String _statusTab = 'all'; // 'all', 'pending', 'completed', 'cancelled'
  String _orderType = 'all'; // 'all', 'dine_in', 'takeaway', 'delivery'
  String _period = 'all'; // 'all', 'today', 'week', 'month'
  String _searchQuery = '';
  int _perPage = 25;
  int _currentPage = 1;

  String _formatDateTime(String createdAt) {
    if (createdAt.trim().isEmpty) return '';
    try {
      String formatted = createdAt.trim();
      if (!formatted.contains('T') && formatted.contains(' ')) {
        formatted = formatted.replaceFirst(' ', 'T');
      }
      if (!formatted.endsWith('Z') && !RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(formatted)) {
        formatted = '${formatted}Z';
      }
      DateTime dt = DateTime.parse(formatted).toLocal();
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
    } catch (_) {
      return createdAt;
    }
  }

  String _formatItemsSummary(List<CartItem> items) {
    if (items.isEmpty) return 'No items';
    if (items.length == 1) {
      return '${items.first.qty}x ${items.first.name}';
    }
    return '${items.first.qty}x ${items.first.name} (+${items.length - 1} more)';
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Apply Filters
    List<OrderModel> filtered = provider.orders.where((o) {
      // 1. Status Tab
      if (_statusTab == 'pending') {
        if (o.paymentStatus != 'unpaid' || o.status == 'cancelled') return false;
      } else if (_statusTab == 'completed') {
        if (o.status != 'completed') return false;
      } else if (_statusTab == 'cancelled') {
        if (o.status != 'cancelled') return false;
      }

      // 2. Order Type
      if (_orderType != 'all' && o.orderType != _orderType) return false;

      // 3. Period
      if (_period != 'all') {
        DateTime dt = o.createdAtLocal;
        DateTime now = DateTime.now();
        if (_period == 'today') {
          DateTime currentBizDate = provider.getBusinessDate();
          DateTime orderBizDate = provider.getBusinessDate(timestamp: dt);
          if (orderBizDate.year != currentBizDate.year ||
              orderBizDate.month != currentBizDate.month ||
              orderBizDate.day != currentBizDate.day) return false;
        } else if (_period == 'week') {
          if (now.difference(dt).inDays > 7) return false;
        } else if (_period == 'month') {
          if (now.difference(dt).inDays > 30) return false;
        }
      }

      // 4. Search Query
      if (_searchQuery.trim().isNotEmpty) {
        String q = _searchQuery.trim().toLowerCase();
        bool matchId = o.displayOrderNum.toLowerCase().contains(q) || o.localId.toLowerCase().contains(q);
        bool matchCustomer = o.customerName.toLowerCase().contains(q);
        bool matchPhone = (o.customerPhone ?? '').toLowerCase().contains(q);
        bool matchRider = (o.riderName ?? '').toLowerCase().contains(q);
        bool matchItem = o.items.any((i) => i.name.toLowerCase().contains(q));
        if (!matchId && !matchCustomer && !matchPhone && !matchRider && !matchItem) return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 900) {
            return _buildDesktopLayout(context, provider, filtered);
          } else {
            return _buildMobileLayout(context, provider, filtered);
          }
        },
      ),
    );
  }

  // ==========================================
  // DESKTOP LAYOUT (High-Contrast & Matching Web Image)
  // ==========================================
  Widget _buildDesktopLayout(BuildContext context, AppProvider provider, List<OrderModel> filtered) {
    int totalPages = (filtered.length / _perPage).ceil();
    if (totalPages < 1) totalPages = 1;
    if (_currentPage > totalPages) _currentPage = totalPages;

    int startIndex = (filtered.length == 0) ? 0 : (_currentPage - 1) * _perPage;
    int endIndex = (startIndex + _perPage).clamp(0, filtered.length);
    List<OrderModel> pageOrders = filtered.sublist(startIndex, endIndex);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section & Status Tabs Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Title & Subtitle
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Orders & Deliveries',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Track order history, manage deliveries, and filter orders dynamically.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // Right Status Tab Pills (Matching uploaded screenshot)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    _statusPillTab('all', 'All Orders (${provider.orders.length})'),
                    _statusPillTab('pending', 'Pending COD'),
                    _statusPillTab('completed', 'Completed'),
                    _statusPillTab('cancelled', 'Cancelled'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Filters Card Row (Search + Dropdowns)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Row(
              children: [
                // Search Input Field
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      onChanged: (val) => setState(() {
                        _searchQuery = val;
                        _currentPage = 1;
                      }),
                      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                      decoration: const InputDecoration(
                        hintText: 'Search Order ID (#), Customer, Phone, or Rider...',
                        hintStyle: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        prefixIcon: Icon(Icons.search, size: 18, color: Color(0xFF475569)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Order Type Dropdown
                _buildDropdownLabel(
                  'Type:',
                  DropdownButton<String>(
                    value: _orderType,
                    underline: const SizedBox(),
                    isDense: true,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All Order Types')),
                      DropdownMenuItem(value: 'dine_in', child: Text('Dine In')),
                      DropdownMenuItem(value: 'takeaway', child: Text('Takeaway')),
                      DropdownMenuItem(value: 'delivery', child: Text('Delivery')),
                    ],
                    onChanged: (val) => setState(() {
                      _orderType = val ?? 'all';
                      _currentPage = 1;
                    }),
                  ),
                ),
                const SizedBox(width: 12),

                // Period Dropdown
                _buildDropdownLabel(
                  'Period:',
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.deepOrange),
                      const SizedBox(width: 4),
                      DropdownButton<String>(
                        value: _period,
                        underline: const SizedBox(),
                        isDense: true,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Time')),
                          DropdownMenuItem(value: 'today', child: Text('Today')),
                          DropdownMenuItem(value: 'week', child: Text('This Week')),
                          DropdownMenuItem(value: 'month', child: Text('This Month')),
                        ],
                        onChanged: (val) => setState(() {
                          _period = val ?? 'all';
                          _currentPage = 1;
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // Per Page Dropdown
                _buildDropdownLabel(
                  'Show:',
                  DropdownButton<int>(
                    value: _perPage,
                    underline: const SizedBox(),
                    isDense: true,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10 / page')),
                      DropdownMenuItem(value: 25, child: Text('25 / page')),
                      DropdownMenuItem(value: 50, child: Text('50 / page')),
                      DropdownMenuItem(value: 100, child: Text('100 / page')),
                    ],
                    onChanged: (val) => setState(() {
                      _perPage = val ?? 25;
                      _currentPage = 1;
                    }),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Orders Data Table Container
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                // Table Header Row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: const Row(
                    children: [
                      Expanded(flex: 2, child: Text('Order ID & Date', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                      Expanded(flex: 2, child: Text('Customer Details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                      Expanded(flex: 2, child: Text('Type & Items', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                      Expanded(flex: 2, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                      Expanded(flex: 2, child: Text('Total', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                      SizedBox(width: 140, child: Text('Actions', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF0F172A)))),
                    ],
                  ),
                ),

                // Table Data Rows
                if (pageOrders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'No orders found matching your search or filters.',
                          style: TextStyle(fontSize: 14, color: Color(0xFF334155), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: pageOrders.length,
                    separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (context, index) {
                      final order = pageOrders[index];
                      String orderIdShort = order.displayOrderNum;
                      bool isCancelled = order.status == 'cancelled';
                      bool isCompleted = order.status == 'completed';
                      bool isPaid = order.paymentStatus == 'paid';

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        child: Row(
                          children: [
                            // 1. Order ID & Date
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#$orderIdShort',
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatDateTime(order.createdAt),
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),

                            // 2. Customer Details
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.customerName.isEmpty ? 'Walk-in' : order.customerName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                                  ),
                                  if (order.customerPhone != null && order.customerPhone!.isNotEmpty)
                                    Text(
                                      order.customerPhone!,
                                      style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                                    ),
                                  if (order.riderName != null && order.riderName!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2.0),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.two_wheeler, size: 12, color: Colors.deepOrange),
                                          const SizedBox(width: 3),
                                          Expanded(
                                            child: Text(
                                              'Rider: ${order.riderName}',
                                              style: const TextStyle(fontSize: 11, color: Colors.deepOrange, fontWeight: FontWeight.bold),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // 3. Type & Items
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    order.orderType == 'dine_in'
                                        ? 'Dine In'
                                        : (order.orderType == 'delivery'
                                            ? 'Delivery${order.riderName != null && order.riderName!.isNotEmpty ? " • Rider: ${order.riderName}" : ""}'
                                            : 'Takeaway'),
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatItemsSummary(order.items),
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),

                            // 4. Status Column (ORDER badge & PAYMENT badge matching web image)
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Text('ORDER', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isCancelled
                                              ? Colors.red.shade50
                                              : (isCompleted ? Colors.green.shade50 : Colors.red.shade50),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isCancelled ? 'CANCELLED' : (isCompleted ? 'COMPLETED' : 'PENDING'),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: isCancelled
                                                ? Colors.red.shade800
                                                : (isCompleted ? Colors.green.shade800 : Colors.red.shade800),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Text('PAYMENT', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.5)),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: isPaid ? Colors.green.shade50 : Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isPaid ? 'PAID' : 'UNPAID',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: isPaid ? Colors.green.shade800 : Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // 5. Total
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${provider.currencySymbol}${order.total.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF0F172A)),
                              ),
                            ),

                            // 6. Action Buttons (View, Edit, Cancel, Print + Mark Paid Pill)
                            SizedBox(
                              width: 170,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Top Row: View | Edit | Cancel | Print Dropdown
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // 1. Eye / View Receipt Button
                                      _actionIconButton(
                                        icon: Icons.visibility_outlined,
                                        color: const Color(0xFF334155),
                                        bgColor: Colors.grey.shade100,
                                        tooltip: 'View Order Receipt',
                                        onTap: () => PrinterService.showPrintPreview(context, order, provider),
                                      ),
                                      const SizedBox(width: 5),

                                      // 2. Edit Button
                                      _actionIconButton(
                                        icon: Icons.edit_outlined,
                                        color: Colors.blue.shade600,
                                        bgColor: Colors.blue.shade50,
                                        tooltip: 'Edit Order Items',
                                        onTap: () => _showEditOrderDialog(context, provider, order),
                                      ),
                                      const SizedBox(width: 5),

                                      // 3. Cancel Button
                                      _actionIconButton(
                                        icon: Icons.highlight_off_rounded,
                                        color: isCancelled ? Colors.grey : Colors.red.shade600,
                                        bgColor: isCancelled ? Colors.grey.shade100 : Colors.red.shade50,
                                        tooltip: 'Cancel Order',
                                        onTap: isCancelled
                                            ? null
                                            : () {
                                                provider.cancelOrder(order.localId);
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Order Cancelled!'), backgroundColor: Colors.red),
                                                );
                                              },
                                      ),
                                      const SizedBox(width: 5),

                                      // 4. Print Dropdown Button (Print Icon + Down Arrow)
                                      PopupMenuButton<PrintOption>(
                                        tooltip: 'Print Ticket',
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        onSelected: (option) => PrinterService.directPrint(order, provider, option: option),
                                        itemBuilder: (ctx) => [
                                          const PopupMenuItem(
                                            value: PrintOption.both,
                                            child: Row(
                                              children: [
                                                Icon(Icons.print, size: 16, color: Colors.orange),
                                                SizedBox(width: 8),
                                                Text('Print Both (Receipt + KOT)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: PrintOption.receiptOnly,
                                            child: Row(
                                              children: [
                                                Icon(Icons.receipt, size: 16, color: Colors.blue),
                                                SizedBox(width: 8),
                                                Text('Receipt Only', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                          const PopupMenuItem(
                                            value: PrintOption.kotOnly,
                                            child: Row(
                                              children: [
                                                Icon(Icons.soup_kitchen, size: 16, color: Colors.green),
                                                SizedBox(width: 8),
                                                Text('KOT Ticket Only', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                        ],
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
                                          decoration: BoxDecoration(
                                            color: Colors.green.shade50,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.print_outlined, size: 16, color: Colors.green.shade700),
                                              const SizedBox(width: 2),
                                              Icon(Icons.keyboard_arrow_down, size: 13, color: Colors.green.shade700),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Bottom Row: Mark Paid Pill Button (Matching user uploaded screenshot)
                                  if (!isPaid && !isCancelled) ...[
                                    const SizedBox(height: 7),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () {
                                        provider.updateOrderPaymentStatus(order.localId, 'paid');
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Order marked as Paid!'), backgroundColor: Colors.green),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6.5),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00C853), // Vivid Emerald Green
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF00C853).withOpacity(0.35),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.payments_outlined, color: Colors.white, size: 15),
                                            SizedBox(width: 6),
                                            Text(
                                              'Mark Paid',
                                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                // Table Footer / Pagination Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                    border: Border(top: BorderSide(color: Colors.grey.shade200)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        filtered.isEmpty
                            ? 'Showing 0 orders'
                            : 'Showing ${startIndex + 1} to $endIndex of ${filtered.length} entries',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.bold),
                      ),

                      // Pagination Controls
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left, size: 20),
                            onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Page $_currentPage of $totalPages',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.chevron_right, size: 20),
                            onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Desktop Action Icon Button Helper
  Widget _actionIconButton({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required String tooltip,
    VoidCallback? onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }

  Widget _buildDropdownLabel(String label, Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          child,
        ],
      ),
    );
  }

  Widget _statusPillTab(String tabKey, String label) {
    bool isSelected = _statusTab == tabKey;
    return GestureDetector(
      onTap: () => setState(() {
        _statusTab = tabKey;
        _currentPage = 1;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.deepOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // MOBILE LAYOUT (Pure White Cards & All Filters Enabled)
  // ==========================================
  Widget _buildMobileLayout(BuildContext context, AppProvider provider, List<OrderModel> filtered) {
    int totalPages = (filtered.length / _perPage).ceil();
    if (totalPages < 1) totalPages = 1;
    if (_currentPage > totalPages) _currentPage = totalPages;

    int startIndex = (filtered.length == 0) ? 0 : (_currentPage - 1) * _perPage;
    int endIndex = (startIndex + _perPage).clamp(0, filtered.length);
    List<OrderModel> pageOrders = filtered.sublist(startIndex, endIndex);

    return Column(
      children: [
        // Top Filter Bar Container (Pure White)
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // 1. Status Filter Tabs (Pills)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _filterChip('all', 'All Orders (${provider.orders.length})'),
                    const SizedBox(width: 8),
                    _filterChip('pending', 'Pending COD'),
                    const SizedBox(width: 8),
                    _filterChip('completed', 'Completed'),
                    const SizedBox(width: 8),
                    _filterChip('cancelled', 'Cancelled'),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 2. Search Input Box
              TextField(
                onChanged: (val) => setState(() {
                  _searchQuery = val;
                  _currentPage = 1;
                }),
                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'Search Order ID (#), Customer, Phone, Rider...',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  prefixIcon: const Icon(Icons.search, size: 18, color: Colors.deepOrange),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),

              // 3. Secondary Filters Row on Mobile (Type, Period, Show/Per Page)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Type Filter Dropdown
                    _buildDropdownLabel(
                      'Type:',
                      DropdownButton<String>(
                        value: _orderType,
                        underline: const SizedBox(),
                        isDense: true,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Types')),
                          DropdownMenuItem(value: 'dine_in', child: Text('Dine In')),
                          DropdownMenuItem(value: 'takeaway', child: Text('Takeaway')),
                          DropdownMenuItem(value: 'delivery', child: Text('Delivery')),
                        ],
                        onChanged: (val) => setState(() {
                          _orderType = val ?? 'all';
                          _currentPage = 1;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Period Filter Dropdown
                    _buildDropdownLabel(
                      'Period:',
                      DropdownButton<String>(
                        value: _period,
                        underline: const SizedBox(),
                        isDense: true,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Time')),
                          DropdownMenuItem(value: 'today', child: Text('Today')),
                          DropdownMenuItem(value: 'week', child: Text('This Week')),
                          DropdownMenuItem(value: 'month', child: Text('This Month')),
                        ],
                        onChanged: (val) => setState(() {
                          _period = val ?? 'all';
                          _currentPage = 1;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Show / Per Page Dropdown
                    _buildDropdownLabel(
                      'Show:',
                      DropdownButton<int>(
                        value: _perPage,
                        underline: const SizedBox(),
                        isDense: true,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        items: const [
                          DropdownMenuItem(value: 10, child: Text('10 / page')),
                          DropdownMenuItem(value: 25, child: Text('25 / page')),
                          DropdownMenuItem(value: 50, child: Text('50 / page')),
                          DropdownMenuItem(value: 100, child: Text('100 / page')),
                        ],
                        onChanged: (val) => setState(() {
                          _perPage = val ?? 25;
                          _currentPage = 1;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Mobile Cards List (PURE WHITE CARDS - Removed orangish shade)
        Expanded(
          child: pageOrders.isEmpty
              ? Center(
                  child: Text(
                    'No orders found matching your filters.',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: pageOrders.length,
                  itemBuilder: (context, index) {
                    final order = pageOrders[index];
                    String orderIdShort = order.displayOrderNum;
                    bool isCancelled = order.status == 'cancelled';
                    bool isCompleted = order.status == 'completed';
                    bool isPaid = order.paymentStatus == 'paid';

                    return Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey.shade200, width: 1.0),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showOrderActionsModal(context, provider, order),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Card Header Row: Sync Icon + Order # + Total
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: order.synced ? Colors.green.shade50 : Colors.amber.shade50,
                                    child: Icon(
                                      order.synced ? Icons.cloud_done : Icons.cloud_off,
                                      size: 18,
                                      color: order.synced ? Colors.green.shade700 : Colors.amber.shade800,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Order #$orderIdShort',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        Text(
                                          '${order.customerName.isEmpty ? "Walk-in" : order.customerName} • ${order.orderType.toUpperCase()}${order.riderName != null && order.riderName!.isNotEmpty ? " (🛵 ${order.riderName})" : ""} • ${order.items.length} items',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${provider.currencySymbol}${order.total.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Card Footer Row: Date & Status Badges
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDateTime(order.createdAt),
                                    style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                                  ),
                                  Row(
                                    children: [
                                      // Order Status Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isCancelled
                                              ? Colors.red.shade50
                                              : (isCompleted ? Colors.green.shade50 : Colors.red.shade50),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isCancelled ? 'CANCELLED' : (isCompleted ? 'COMPLETED' : 'PENDING'),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: isCancelled
                                                ? Colors.red.shade800
                                                : (isCompleted ? Colors.green.shade800 : Colors.red.shade800),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),

                                      // Payment Status Badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isPaid ? Colors.green.shade50 : Colors.amber.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          isPaid ? 'PAID' : 'UNPAID',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            color: isPaid ? Colors.green.shade800 : Colors.amber.shade900,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),

        // Mobile Pagination Bar
        if (filtered.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${startIndex + 1}-$endIndex of ${filtered.length}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 20),
                      onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                    ),
                    Text('Page $_currentPage / $totalPages', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 20),
                      onPressed: _currentPage < totalPages ? () => setState(() => _currentPage++) : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _filterChip(String key, String label) {
    bool isSelected = _statusTab == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) => setState(() {
        _statusTab = key;
        _currentPage = 1;
      }),
      selectedColor: Colors.deepOrange,
      labelStyle: TextStyle(color: isSelected ? Colors.white : const Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 12),
      backgroundColor: Colors.grey.shade100,
    );
  }

  void _showOrderActionsModal(BuildContext context, AppProvider provider, OrderModel order) {
    String orderIdShort = order.displayOrderNum;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order #$orderIdShort Options',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text('${order.customerName.isEmpty ? "Walk-in" : order.customerName} • ${provider.currencySymbol}${order.total.toStringAsFixed(2)}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 20),

            // Option 0: Mark as Paid
            if (order.paymentStatus != 'paid' && order.status != 'cancelled') ...[
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  provider.updateOrderPaymentStatus(order.localId, 'paid');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order marked as Paid!'), backgroundColor: Colors.green),
                  );
                },
                icon: const Icon(Icons.payments, color: Colors.white),
                label: const Text('Mark as Paid', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
            ],

            // Option 1: Edit Order Items & Customer Info
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.pop(context);
                _showEditOrderDialog(context, provider, order);
              },
              icon: const Icon(Icons.edit_square, color: Colors.white),
              label: const Text('Edit / Add Items to Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),

            // Option 2: Cancel Order
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.pop(context);
                provider.cancelOrder(order.localId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Order Cancelled!'), backgroundColor: Colors.red),
                );
              },
              icon: const Icon(Icons.cancel, color: Colors.red),
              label: const Text('Cancel Order', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 10),

            // Option 3: View Receipt
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.blue),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.pop(context);
                PrinterService.showPrintPreview(context, order, provider);
              },
              icon: const Icon(Icons.receipt_long, color: Colors.blue),
              label: const Text('View Receipt / Bill', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditOrderDialog(BuildContext context, AppProvider provider, OrderModel order) {
    List<CartItem> editableItems = List.from(order.items);
    final nameController = TextEditingController(text: order.customerName);
    MenuItem? selectedNewItem;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          double subtotal = editableItems.fold(0.0, (sum, i) => sum + (i.price * i.qty));
          double tax = subtotal * (provider.taxPercentage / 100.0);
          double total = subtotal + tax + order.deliveryFee;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              'Edit Order #${order.displayOrderNum}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Customer Name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text('Order Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),

                    ...editableItems.map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0F172A))),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, size: 18),
                                  onPressed: () {
                                    setState(() {
                                      if (item.qty > 1) {
                                        item.qty--;
                                      } else {
                                        editableItems.remove(item);
                                      }
                                    });
                                  },
                                ),
                                Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline, size: 18, color: Colors.deepOrange),
                                  onPressed: () {
                                    setState(() {
                                      item.qty++;
                                    });
                                  },
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 10),

                    // Add new item dropdown
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<MenuItem>(
                              isExpanded: true,
                              hint: const Text('Add item from menu...', style: TextStyle(fontSize: 12)),
                              value: selectedNewItem,
                              items: provider.menuItems.map((m) {
                                return DropdownMenuItem<MenuItem>(
                                  value: m,
                                  child: Text('${m.name} (${provider.currencySymbol}${m.price.toStringAsFixed(0)})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() => selectedNewItem = val);
                              },
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_box, color: Colors.deepOrange, size: 28),
                          onPressed: selectedNewItem == null
                              ? null
                              : () {
                                  setState(() {
                                    int existingIdx = editableItems.indexWhere((i) => i.menuItemId == selectedNewItem!.id);
                                    if (existingIdx > -1) {
                                      editableItems[existingIdx].qty++;
                                    } else {
                                      editableItems.add(CartItem(
                                        menuItemId: selectedNewItem!.id,
                                        cartKey: '${selectedNewItem!.id}',
                                        name: selectedNewItem!.name,
                                        price: selectedNewItem!.price,
                                        qty: 1,
                                      ));
                                    }
                                    selectedNewItem = null;
                                  });
                                },
                        )
                      ],
                    ),
                    const Divider(),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Updated Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('${provider.currencySymbol}${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                      ],
                    )
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                onPressed: () {
                  OrderModel updatedOrder = OrderModel(
                    localId: order.localId,
                    serverId: order.serverId,
                    tableId: order.tableId,
                    orderType: order.orderType,
                    customerName: nameController.text.trim().isEmpty ? 'Walk-in' : nameController.text.trim(),
                    customerPhone: order.customerPhone,
                    deliveryAddress: order.deliveryAddress,
                    subtotal: subtotal,
                    tax: tax,
                    deliveryFee: order.deliveryFee,
                    total: total,
                    paymentMethod: order.paymentMethod,
                    paymentStatus: order.paymentStatus,
                    status: order.status,
                    synced: false,
                    createdAt: order.createdAt,
                    items: editableItems,
                  );

                  provider.updateOrder(updatedOrder);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order changes saved successfully!'), backgroundColor: Colors.green),
                  );
                },
                child: const Text('Save Changes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )
            ],
          );
        },
      ),
    );
  }
}

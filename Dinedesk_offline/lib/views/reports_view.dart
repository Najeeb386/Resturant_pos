import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'Today'; // Today | This Week | This Month | All Time

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<OrderModel> _filterOrdersByPeriod(AppProvider provider, String period) {
    DateTime currentBizDate = provider.getBusinessDate();

    return provider.orders.where((o) {
      if (o.status == 'cancelled') return false;

      DateTime orderBizDate = provider.getBusinessDate(timestamp: o.createdAtLocal);

      if (period == 'Today') {
        return orderBizDate.year == currentBizDate.year &&
            orderBizDate.month == currentBizDate.month &&
            orderBizDate.day == currentBizDate.day;
      } else if (period == 'This Week') {
        DateTime weekStart = currentBizDate.subtract(Duration(days: currentBizDate.weekday - 1));
        return !orderBizDate.isBefore(weekStart);
      } else if (period == 'This Month') {
        DateTime monthStart = DateTime(currentBizDate.year, currentBizDate.month, 1);
        return !orderBizDate.isBefore(monthStart);
      }
      return true; // All Time
    }).toList();
  }

  List<ExpenseModel> _filterExpensesByPeriod(AppProvider provider, List<ExpenseModel> expenses, String period) {
    DateTime currentBizDate = provider.getBusinessDate();

    return expenses.where((e) {
      DateTime? dt = DateTime.tryParse(e.date);
      if (dt == null) return true;
      DateTime expBizDate = provider.getBusinessDate(timestamp: dt);

      if (period == 'Today') {
        return expBizDate.year == currentBizDate.year &&
            expBizDate.month == currentBizDate.month &&
            expBizDate.day == currentBizDate.day;
      } else if (period == 'This Week') {
        DateTime weekStart = currentBizDate.subtract(Duration(days: currentBizDate.weekday - 1));
        return !expBizDate.isBefore(weekStart);
      } else if (period == 'This Month') {
        DateTime monthStart = DateTime(currentBizDate.year, currentBizDate.month, 1);
        return !expBizDate.isBefore(monthStart);
      }
      return true; // All Time
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    final filteredOrders = _filterOrdersByPeriod(provider, _selectedPeriod);
    final filteredExpenses = _filterExpensesByPeriod(provider, provider.expenses, _selectedPeriod);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Header Bar & Period Selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Reports & Analytics Studio',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Financial performance, sales insights, and delivery analytics.',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Period Filter Chips
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: ['Today', 'This Week', 'This Month', 'All Time'].map((p) {
                          bool isSelected = p == _selectedPeriod;
                          return InkWell(
                            onTap: () => setState(() => _selectedPeriod = p),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.deepOrange : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                p,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFF475569),
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3 Tab Navigation Bar
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.deepOrange,
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicatorColor: Colors.deepOrange,
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  tabs: const [
                    Tab(icon: Icon(Icons.account_balance_wallet_outlined, size: 20), text: 'Cash Flow'),
                    Tab(icon: Icon(Icons.shopping_bag_outlined, size: 20), text: 'Product Sales'),
                    Tab(icon: Icon(Icons.delivery_dining_outlined, size: 20), text: 'Delivery Charges'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Tab Body Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCashFlowTab(provider, filteredOrders, filteredExpenses),
                _buildProductSalesTab(provider, filteredOrders),
                _buildDeliveryChargesTab(provider, filteredOrders),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 1: Cash Flow View ---
  Widget _buildCashFlowTab(AppProvider provider, List<OrderModel> orders, List<ExpenseModel> expenses) {
    final paidOrders = orders.where((o) => o.paymentStatus.toLowerCase() == 'paid' || o.status.toLowerCase() == 'completed').toList();
    double totalRevenue = paidOrders.fold(0.0, (sum, o) => sum + o.total);
    double totalTax = paidOrders.fold(0.0, (sum, o) => sum + o.tax);
    double totalExpensesAmount = expenses.fold(0.0, (sum, e) => sum + e.amount);
    double netProfit = totalRevenue - totalExpensesAmount;

    double cashSales = paidOrders.where((o) => o.paymentMethod.toLowerCase().contains('cash')).fold(0.0, (sum, o) => sum + o.total);
    double cardSales = paidOrders.where((o) => o.paymentMethod.toLowerCase().contains('card')).fold(0.0, (sum, o) => sum + o.total);
    double onlineSales = paidOrders.where((o) => !o.paymentMethod.toLowerCase().contains('cash') && !o.paymentMethod.toLowerCase().contains('card')).fold(0.0, (sum, o) => sum + o.total);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Metric Cards Row
          LayoutBuilder(
            builder: (context, constraints) {
              bool isMobile = constraints.maxWidth < 700;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _buildMetricCard(
                    'Total Revenue (Inflow)',
                    '${provider.currencySymbol} ${totalRevenue.toStringAsFixed(2)}',
                    Icons.trending_up,
                    Colors.green,
                    isMobile ? constraints.maxWidth : (constraints.maxWidth - 28) / 3,
                  ),
                  _buildMetricCard(
                    'Total Expenses (Outflow)',
                    '${provider.currencySymbol} ${totalExpensesAmount.toStringAsFixed(2)}',
                    Icons.trending_down,
                    Colors.red,
                    isMobile ? constraints.maxWidth : (constraints.maxWidth - 28) / 3,
                  ),
                  _buildMetricCard(
                    'Net Profit / Cash Flow',
                    '${provider.currencySymbol} ${netProfit.toStringAsFixed(2)}',
                    Icons.account_balance,
                    netProfit >= 0 ? Colors.deepOrange : Colors.red,
                    isMobile ? constraints.maxWidth : (constraints.maxWidth - 28) / 3,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Payment Methods Breakdown
          const Text('Payment Method Inflow Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPaymentBadgeCard('Cash Payments', '${provider.currencySymbol} ${cashSales.toStringAsFixed(2)}', Icons.payments, Colors.green),
              ),

              const SizedBox(width: 12),
              Expanded(
                child: _buildPaymentBadgeCard('Card / POS', '${provider.currencySymbol} ${cardSales.toStringAsFixed(2)}', Icons.credit_card, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildPaymentBadgeCard('Online / Wallet', '${provider.currencySymbol} ${onlineSales.toStringAsFixed(2)}', Icons.account_balance_wallet, Colors.purple),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // GST / Tax Summary
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 1,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
                child: Icon(Icons.receipt, color: Colors.blue.shade700),
              ),
              title: const Text('Sales Tax / GST Collected', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Accumulated from ${orders.length} completed orders'),
              trailing: Text(
                '${provider.currencySymbol} ${totalTax.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- TAB 2: Product Sales View ---
  Widget _buildProductSalesTab(AppProvider provider, List<OrderModel> orders) {
    final paidOrders = orders.where((o) => o.paymentStatus.toLowerCase() == 'paid' || o.status.toLowerCase() == 'completed').toList();
    Map<String, Map<String, dynamic>> productStats = {};

    for (var o in paidOrders) {
      for (var item in o.items) {
        String key = item.name;
        if (!productStats.containsKey(key)) {
          productStats[key] = {
            'name': item.name,
            'qty': 0,
            'revenue': 0.0,
          };
        }
        productStats[key]!['qty'] += item.qty;
        productStats[key]!['revenue'] += (item.price * item.qty);
      }
    }

    List<Map<String, dynamic>> sortedProducts = productStats.values.toList();
    sortedProducts.sort((a, b) => (b['qty'] as int).compareTo(a['qty'] as int));

    if (sortedProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No product sales recorded in selected period.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: sortedProducts.length,
      itemBuilder: (context, index) {
        final prod = sortedProducts[index];
        int rank = index + 1;
        Color rankColor = rank == 1 ? Colors.amber.shade800 : (rank == 2 ? Colors.grey.shade700 : (rank == 3 ? Colors.brown : Colors.blue.shade700));

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: rankColor.withOpacity(0.12),
              child: Text(
                '#$rank',
                style: TextStyle(color: rankColor, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            title: Text(prod['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            subtitle: Text('Total Sold: ${prod['qty']} units', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            trailing: Text(
              '${provider.currencySymbol} ${(prod['revenue'] as double).toStringAsFixed(2)}',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.green.shade800),
            ),
          ),
        );
      },
    );
  }

  // --- TAB 3: Delivery Charges View ---
  Widget _buildDeliveryChargesTab(AppProvider provider, List<OrderModel> orders) {
    final paidOrders = orders.where((o) => o.paymentStatus.toLowerCase() == 'paid' || o.status.toLowerCase() == 'completed').toList();
    final deliveryOrders = paidOrders.where((o) => o.orderType.toLowerCase() == 'delivery').toList();

    double totalDeliveryFees = deliveryOrders.fold(0.0, (sum, o) => sum + o.deliveryFee);

    Map<String, Map<String, dynamic>> riderStats = {};

    for (var o in deliveryOrders) {
      String rider = (o.riderName != null && o.riderName!.trim().isNotEmpty) ? o.riderName!.trim() : 'Unassigned';
      if (!riderStats.containsKey(rider)) {
        riderStats[rider] = {
          'name': rider,
          'count': 0,
          'fee': 0.0,
        };
      }
      riderStats[rider]!['count'] += 1;
      riderStats[rider]!['fee'] += o.deliveryFee;
    }

    List<Map<String, dynamic>> riderList = riderStats.values.toList();
    riderList.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Header Cards
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Total Delivery Orders',
                  '${deliveryOrders.length}',
                  Icons.local_shipping,
                  Colors.blue,
                  double.infinity,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildMetricCard(
                  'Delivery Fee Collected',
                  '${provider.currencySymbol} ${totalDeliveryFees.toStringAsFixed(2)}',
                  Icons.delivery_dining,
                  Colors.deepOrange,
                  double.infinity,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          const Text('Rider Performance & Delivery Fee Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 12),

          riderList.isEmpty
              ? Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.delivery_dining, size: 48, color: Colors.grey),
                      SizedBox(height: 12),
                      Text('No delivery orders in selected period.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: riderList.length,
                  itemBuilder: (context, index) {
                    final r = riderList[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
                          child: Icon(Icons.person, color: Colors.orange.shade800),
                        ),
                        title: Text(r['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text('Deliveries Completed: ${r['count']} orders', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        trailing: Text(
                          '${provider.currencySymbol} ${(r['fee'] as double).toStringAsFixed(2)}',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Colors.deepOrange.shade800),
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBadgeCard(String label, String amount, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          Text(amount, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

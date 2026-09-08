import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    // Filter today's operational business date orders
    DateTime currentBizDate = provider.getBusinessDate();
    List<OrderModel> todayOrders = provider.orders.where((o) {
      if (o.status == 'cancelled') return false;
      DateTime? dt = DateTime.tryParse(o.createdAt);
      if (dt == null) return false;
      DateTime orderBizDate = provider.getBusinessDate(timestamp: dt);
      return orderBizDate.year == currentBizDate.year &&
          orderBizDate.month == currentBizDate.month &&
          orderBizDate.day == currentBizDate.day;
    }).toList();

    double todaySales = todayOrders.fold(0.0, (sum, o) => sum + o.total);
    int todayOrderCount = todayOrders.length;
    int activeOrdersCount = provider.orders.where((o) => o.status == 'pending' || o.status == 'preparing').length;
    int lowStockCount = provider.menuItems.where((i) => i.stockQuantity <= 10).length;

    // Compute last 7 days sales data for Weekly Sales Chart
    List<Map<String, dynamic>> weeklySales = [];
    double maxSales = 1000.0;

    DateTime now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      String dayName = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];

      double dayTotal = provider.orders.where((o) {
        if (o.status == 'cancelled') return false;
        DateTime? dt = DateTime.tryParse(o.createdAt);
        if (dt == null) return false;
        return dt.year == date.year && dt.month == date.month && dt.day == date.day;
      }).fold(0.0, (sum, o) => sum + o.total);

      if (dayTotal > maxSales) maxSales = dayTotal;

      weeklySales.add({
        'day': dayName,
        'date': '${date.day}/${date.month}',
        'sales': dayTotal,
      });
    }

    // Active kitchen orders list for Live Kitchen Feed
    List<OrderModel> kitchenFeedOrders = provider.orders
        .where((o) => o.status != 'completed' && o.status != 'cancelled')
        .toList();
    kitchenFeedOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: LayoutBuilder(
        builder: (context, constraints) {
          bool isDesktop = constraints.maxWidth >= 900;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row (Matching Web Design)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Row(
                          children: [
                            Text(
                              'Welcome back, Owner ',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            Text('👋', style: TextStyle(fontSize: 20)),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Here\'s what\'s happening with your store today.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    // Top Right User Status Avatar / Pill
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3ED),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFD8A8)),
                      ),
                      child: const Center(
                        child: Text(
                          'O',
                          style: TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 4 Metric KPI Cards Grid
                if (isDesktop)
                  Row(
                    children: [
                      Expanded(child: _kpiCard1('Today\'s Revenue', 'Rs${todaySales.toStringAsFixed(2)}', '↗ Today live total')),
                      const SizedBox(width: 14),
                      Expanded(child: _kpiCard2('Today\'s Orders', '$todayOrderCount', '↗ Today total count')),
                      const SizedBox(width: 14),
                      Expanded(child: _kpiCard3('Active Orders', '$activeOrdersCount', '↗ In Kitchen active queue')),
                      const SizedBox(width: 14),
                      Expanded(child: _kpiCard4('Low Stock Items', '$lowStockCount', '↘ Needs Restock inventory alert')),
                    ],
                  )
                else
                  GridView.count(
                    crossAxisCount: constraints.maxWidth >= 550 ? 2 : 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: constraints.maxWidth >= 550 ? 1.6 : 2.2,
                    children: [
                      _kpiCard1('Today\'s Revenue', 'Rs${todaySales.toStringAsFixed(2)}', '↗ Today live total'),
                      _kpiCard2('Today\'s Orders', '$todayOrderCount', '↗ Today total count'),
                      _kpiCard3('Active Orders', '$activeOrdersCount', '↗ In Kitchen active queue'),
                      _kpiCard4('Low Stock Items', '$lowStockCount', '↘ Needs Restock inventory alert'),
                    ],
                  ),
                const SizedBox(height: 20),

                // Main Content Section: Sales Chart + Live Kitchen Feed
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Flex 7: Sales Revenue Chart Card
                      Expanded(
                        flex: 7,
                        child: _salesRevenueChartCard(weeklySales, maxSales),
                      ),
                      const SizedBox(width: 16),
                      // Flex 5: Live Kitchen Feed Card
                      Expanded(
                        flex: 5,
                        child: _liveKitchenFeedCard(kitchenFeedOrders, provider),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      _salesRevenueChartCard(weeklySales, maxSales),
                      const SizedBox(height: 16),
                      _liveKitchenFeedCard(kitchenFeedOrders, provider),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- KPI Card 1: Today's Revenue (Pure White Background, Soft Amber Icon) ---
  Widget _kpiCard1(String label, String value, String subtitle) {
    return _baseKpiCard(
      label: label,
      value: value,
      subtitle: subtitle,
      subtitleColor: const Color(0xFF16A34A), // Green text
      iconBox: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3DC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.attach_money_rounded, color: Color(0xFFE57C00), size: 26),
      ),
    );
  }

  // --- KPI Card 2: Today's Orders (Pure White Background, Soft Blue Icon) ---
  Widget _kpiCard2(String label, String value, String subtitle) {
    return _baseKpiCard(
      label: label,
      value: value,
      subtitle: subtitle,
      subtitleColor: const Color(0xFF16A34A), // Green text
      iconBox: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFE8F1FF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF2563EB), size: 24),
      ),
    );
  }

  // --- KPI Card 3: Active Orders (Pure White Background, Soft Pink Icon) ---
  Widget _kpiCard3(String label, String value, String subtitle) {
    return _baseKpiCard(
      label: label,
      value: value,
      subtitle: subtitle,
      subtitleColor: Colors.deepOrange, // Orange text
      iconBox: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFFFEAEA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.credit_card_outlined, color: Color(0xFFEF4444), size: 24),
      ),
    );
  }

  // --- KPI Card 4: Low Stock Items (Pure White Background, Soft Green Icon) ---
  Widget _kpiCard4(String label, String value, String subtitle) {
    return _baseKpiCard(
      label: label,
      value: value,
      subtitle: subtitle,
      subtitleColor: const Color(0xFFDC2626), // Red text
      iconBox: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFE6F4EA),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.trending_up_rounded, color: Color(0xFF16A34A), size: 24),
      ),
    );
  }

  // --- Base KPI Card Layout matching Mockup Image ---
  Widget _baseKpiCard({
    required String label,
    required String value,
    required String subtitle,
    required Color subtitleColor,
    required Widget iconBox,
  }) {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              iconBox,
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: subtitleColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // --- Sales Revenue (Last 7 Days) Card ---
  Widget _salesRevenueChartCard(List<Map<String, dynamic>> weeklySales, double maxSales) {
    List<double> ySteps = [
      maxSales,
      maxSales * 0.75,
      maxSales * 0.50,
      maxSales * 0.25,
      0.0,
    ];

    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Sales Revenue (Last 7 Days)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Real-time DB Data',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Chart with Y-axis gridlines + X-axis day labels
          SizedBox(
            height: 240,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Y-Axis Labels Column
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: ySteps.map((stepVal) {
                    return Text(
                      stepVal >= 1000 ? stepVal.toStringAsFixed(0) : stepVal.toStringAsFixed(0),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 12),

                // Chart Grid & Bars Stack
                Expanded(
                  child: Stack(
                    children: [
                      // Horizontal Grid Lines
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(5, (_) {
                          return const Divider(height: 1, color: Color(0xFFF1F5F9));
                        }),
                      ),

                      // Vertical Orange Bars
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24.0, top: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: weeklySales.map((d) {
                            double sales = d['sales'] as double;
                            double barRatio = maxSales > 0 ? (sales / maxSales) : 0.0;
                            if (barRatio > 1.0) barRatio = 1.0;

                            return LayoutBuilder(
                              builder: (context, barConstraints) {
                                double availableHeight = barConstraints.maxHeight;
                                double computedHeight = availableHeight * barRatio;
                                if (computedHeight < 4 && sales > 0) computedHeight = 4;

                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 32,
                                      height: computedHeight,
                                      decoration: BoxDecoration(
                                        color: sales > 0 ? Colors.deepOrange : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ),

                      // X-Axis Day Labels Row at Bottom
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: weeklySales.map((d) {
                            return Text(
                              d['day'],
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            );
                          }).toList(),
                        ),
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

  // --- Live Kitchen Feed Card ---
  Widget _liveKitchenFeedCard(List<OrderModel> kitchenFeedOrders, AppProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Live Kitchen Feed',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),

          kitchenFeedOrders.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.0),
                  child: Center(
                    child: Text(
                      'No active orders in kitchen queue.',
                      style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kitchenFeedOrders.length > 5 ? 5 : kitchenFeedOrders.length,
                  separatorBuilder: (_, __) => const Divider(height: 20, color: Color(0xFFF1F5F9)),
                  itemBuilder: (context, index) {
                    final order = kitchenFeedOrders[index];
                    String ticketNum = order.serverId != null
                        ? order.serverId.toString()
                        : (order.localId.length >= 3 ? order.localId.substring(order.localId.length - 3) : order.localId);

                    String orderTypeStr = order.orderType == 'dine_in'
                        ? 'Dine-In'
                        : (order.orderType == 'takeaway' ? 'Takeaway' : 'Delivery');

                    String timeAgoStr = _calculateTimeAgo(order.createdAt);
                    bool isPreparing = order.status == 'preparing';

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '#$ticketNum',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Text('•', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                const SizedBox(width: 4),
                                Text(
                                  orderTypeStr,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${provider.currencySymbol}${order.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isPreparing ? const Color(0xFFFFF7ED) : const Color(0xFFFDE8E8),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isPreparing ? 'PREPARING' : 'PENDING',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: isPreparing ? Colors.deepOrange : const Color(0xFFE11D48),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timeAgoStr,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF94A3B8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ],
      ),
    );
  }

  String _calculateTimeAgo(String createdAt) {
    try {
      DateTime dt = DateTime.parse(createdAt);
      Duration diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes} minutes ago';
      if (diff.inHours < 24) return '${diff.inHours} hours ago';
      return '${diff.inDays} days ago';
    } catch (_) {
      return 'Recently';
    }
  }
}

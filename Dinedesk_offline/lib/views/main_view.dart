import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';
import '../services/sync_service.dart';
import 'dashboard_view.dart';
import 'pos_view.dart';
import 'orders_view.dart';
import 'kitchen_view.dart';
import 'tables_view.dart';
import 'menu_view.dart';
import 'inventory_view.dart';
import 'expenses_view.dart';
import 'staff_view.dart';
import 'reports_view.dart';
import 'settings_view.dart';
import 'package:url_launcher/url_launcher.dart';
import 'threed_studio_view.dart';
import 'login_view.dart';

class MainView extends StatefulWidget {
  const MainView({super.key});

  @override
  State<MainView> createState() => _MainViewState();
}

class _MainViewState extends State<MainView> {
  int _currentIndex = 1; // Default to POS Billing
  bool _isSidebarCollapsed = false;

  final List<Widget> _views = const [
    DashboardView(),
    PosView(),
    OrdersView(),
    TablesView(),
    KitchenView(),
    InventoryView(),
    MenuView(),
    ThreeDStudioView(),
    ExpensesView(),
    ReportsView(),
    StaffView(),
    SettingsView(),
  ];

  final List<String> _titles = const [
    'Dashboard Overview',
    'POS Billing',
    'Orders & History',
    'Tables',
    'Kitchen Display System (KDS)',
    'Inventory & Stock',
    'Menu Items',
    'AI 3D Menu Studio',
    'Expenses Tracker',
    'Reports & Analytics',
    'Staff Roster',
    'Settings & Restaurant Profile',
  ];

  final List<String> _featureKeys = const [
    'dashboard',
    'pos_billing',
    'orders',
    'tables',
    'kitchen',
    'inventory',
    'menu',
    '3d_studio',
    'expenses',
    'reports',
    'staff',
    'settings',
  ];

  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout from Terminal?'),
        content: const Text('Are you sure you want to log out of your DineDesk POS session?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await ApiService.logout();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginView()));
    }
  }

  Widget _buildDesktopSidebar(BuildContext context, AppProvider provider, int activeIndex) {
    final double width = _isSidebarCollapsed ? 70 : 240;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header / Logo & Collapse Toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: const BoxDecoration(
              color: Color(0xFFFF5722),
            ),
            child: Row(
              children: [
                if (!_isSidebarCollapsed) ...[
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.restaurant_menu, color: Colors.white, size: 26),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.restaurantName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Expanded(
                    child: Center(
                      child: Icon(Icons.restaurant_menu, color: Colors.white, size: 26),
                    ),
                  ),
                ],
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    _isSidebarCollapsed ? Icons.chevron_right : Icons.chevron_left,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarCollapsed = !_isSidebarCollapsed;
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Navigation Items List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _views.length,
              itemBuilder: (context, idx) {
                return _buildSidebarNavItem(idx, provider, activeIndex);
              },
            ),
          ),

          // Logout Button at Bottom
          const Divider(height: 1),
          Tooltip(
            message: _isSidebarCollapsed ? 'Logout Terminal' : '',
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: _isSidebarCollapsed ? 12 : 16, vertical: 4),
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: _isSidebarCollapsed
                  ? null
                  : const Text('Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13)),
              onTap: () => _handleLogout(context),
            ),
          ),

        ],
      ),
    );
  }

  Widget _buildSidebarNavItem(int idx, AppProvider provider, int activeIndex) {
    final navIcons = const [
      Icons.dashboard,
      Icons.point_of_sale,
      Icons.receipt_long,
      Icons.table_restaurant,
      Icons.soup_kitchen,
      Icons.inventory,
      Icons.restaurant_menu,
      Icons.auto_awesome,
      Icons.account_balance_wallet,
      Icons.bar_chart,
      Icons.people,
      Icons.settings,
    ];

    final labels = const [
      'Dashboard',
      'POS Billing',
      'Orders',
      'Tables',
      'Kitchen',
      'Inventory',
      'Menu',
      'AI 3D Studio',
      'Expenses',
      'Reports',
      'Staff',
      'Settings',
    ];

    String key = _featureKeys[idx];
    bool isAllowed = key == 'dashboard' || key == 'settings' || provider.isFeatureAllowed(key);
    bool isActive = idx == activeIndex;

    Color color = !isAllowed
        ? Colors.grey.shade400
        : (isActive ? const Color(0xFFFF5722) : const Color(0xFF475569));

    Widget tile = InkWell(
      onTap: () {
        if (!isAllowed) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⚠️ Feature not included in your current subscription plan.')),
          );
          return;
        }
        provider.setNavIndex(idx);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFFFF0EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: isActive ? Border.all(color: const Color(0xFFFF5722).withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(navIcons[idx], color: color, size: 20),
            if (!_isSidebarCollapsed) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  labels[idx],
                  style: TextStyle(
                    color: !isAllowed ? Colors.grey : (isActive ? const Color(0xFFFF5722) : const Color(0xFF334155)),
                    fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!isAllowed)
                const Icon(Icons.lock, size: 12, color: Colors.grey),
            ],
          ],
        ),
      ),
    );

    if (_isSidebarCollapsed) {
      return Tooltip(
        message: labels[idx] + (!isAllowed ? ' (Locked)' : ''),
        child: tile,
      );
    }
    return tile;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    int activeIndex = provider.currentNavIndex;
    bool isDesktop = MediaQuery.of(context).size.width >= 900;

    // 1. Check 7-Day Offline Lockout Rule
    if (provider.isOfflineLocked) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.red.shade900.withOpacity(0.3), shape: BoxShape.circle),
                    child: const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.redAccent),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Offline Usage Limit Reached',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This terminal has been operating offline for ${provider.offlineDaysCount} days. To ensure data integrity and subscription validity, please connect to the internet to sync with DineDesk server.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.sync, color: Colors.white),
                      label: const Text('Connect Internet & Sync Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        await provider.refreshFromApi();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 2. Check Subscription Status Lockout Rule
    if (provider.isSubscriptionLocked) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.amber.shade900.withOpacity(0.3), shape: BoxShape.circle),
                    child: const Icon(Icons.lock_clock, size: 64, color: Colors.amberAccent),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Subscription ${provider.subscriptionStatus.toUpperCase()}',
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your restaurant subscription plan is currently ${provider.subscriptionStatus}. Please renew your subscription plan via the web admin portal to restore terminal access.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text('Re-check Subscription Status', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        await provider.refreshFromApi();
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    icon: const Icon(Icons.logout, color: Colors.white70),
                    label: const Text('Logout', style: TextStyle(color: Colors.white70)),
                    onPressed: () => _handleLogout(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 3. Normal App Shell
    Widget mainContent = Scaffold(
      appBar: AppBar(
        title: Text(_titles[activeIndex], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        foregroundColor: Colors.black87,
        actions: [
          // Network Sync Pill Badge
          Container(
            margin: const EdgeInsets.only(right: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: provider.syncStatus == SyncStatus.offline ? Colors.red.shade50 : Colors.green.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: provider.syncStatus == SyncStatus.offline ? Colors.red.shade300 : Colors.green.shade300,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: provider.syncStatus == SyncStatus.offline ? Colors.red.shade600 : Colors.green.shade600,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  provider.syncStatus == SyncStatus.offline ? 'Offline' : 'Online',
                  style: TextStyle(
                    color: provider.syncStatus == SyncStatus.offline ? Colors.red.shade800 : Colors.green.shade800,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (provider.isAppUpdateAvailable)
            IconButton(
              icon: const Icon(Icons.system_update, color: Color(0xFF6366F1)),
              tooltip: 'App Update Available (v${provider.latestAppVersion})',
              onPressed: () => _showUpdateDialog(context, provider),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Sync Data',
            onPressed: () => provider.refreshFromApi(),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            tooltip: 'Logout',
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      drawer: isDesktop
          ? null
          : NavigationDrawer(
              selectedIndex: activeIndex,
              backgroundColor: Colors.white,
              indicatorColor: Colors.white,
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFFF5722), width: 1.5),
              ),
              onDestinationSelected: (idx) {
                String key = _featureKeys[idx];
                if (key != 'dashboard' && key != 'settings' && !provider.isFeatureAllowed(key)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('⚠️ Feature not included in your current subscription plan.')),
                  );
                  return;
                }
                provider.setNavIndex(idx);
                Navigator.pop(context);
              },
              children: [
                DrawerHeader(
                  margin: EdgeInsets.zero,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF5722),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 44,
                        color: Colors.white,
                        errorBuilder: (context, error, stackTrace) => Text(
                          '🍽️ ${provider.restaurantName}',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${provider.restaurantName} Terminal',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                _buildDrawerDestination(0, Icons.dashboard, 'Dashboard', 'dashboard', provider, activeIndex),
                _buildDrawerDestination(1, Icons.point_of_sale, 'POS Billing', 'pos_billing', provider, activeIndex),
                _buildDrawerDestination(2, Icons.receipt_long, 'Orders', 'orders', provider, activeIndex),
                _buildDrawerDestination(3, Icons.table_restaurant, 'Tables', 'tables', provider, activeIndex),
                _buildDrawerDestination(4, Icons.soup_kitchen, 'Kitchen', 'kitchen', provider, activeIndex),
                _buildDrawerDestination(5, Icons.inventory, 'Inventory & Stock', 'inventory', provider, activeIndex),
                _buildDrawerDestination(6, Icons.restaurant_menu, 'Menu', 'menu', provider, activeIndex),
                _buildDrawerDestination(7, Icons.auto_awesome, 'AI 3D Menu Studio', '3d_studio', provider, activeIndex),
                _buildDrawerDestination(8, Icons.account_balance_wallet, 'Expenses', 'expenses', provider, activeIndex),
                _buildDrawerDestination(9, Icons.bar_chart, 'Reports', 'reports', provider, activeIndex),
                _buildDrawerDestination(10, Icons.people, 'Staff', 'staff', provider, activeIndex),
                _buildDrawerDestination(11, Icons.settings, 'Settings', 'settings', provider, activeIndex),
                
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Logout Terminal', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    _handleLogout(context);
                  },
                ),
              ],
            ),
      body: Column(
        children: [
          if (provider.isAppUpdateAvailable) _buildUpdateBanner(context, provider),
          Expanded(child: _views[activeIndex]),
        ],
      ),
    );

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            _buildDesktopSidebar(context, provider, activeIndex),
            Expanded(child: mainContent),
          ],
        ),
      );
    }

    return mainContent;
  }


  NavigationDrawerDestination _buildDrawerDestination(
    int index,
    IconData icon,
    String label,
    String featureKey,
    AppProvider provider,
    int activeIndex,
  ) {
    bool isAllowed = featureKey == 'dashboard' || featureKey == 'settings' || provider.isFeatureAllowed(featureKey);
    bool isActive = index == activeIndex;

    Color iconColor;
    Color textColor;

    if (!isAllowed) {
      iconColor = Colors.grey;
      textColor = Colors.grey;
    } else if (isActive) {
      iconColor = const Color(0xFFFF5722);
      textColor = const Color(0xFFFF5722);
    } else {
      iconColor = const Color(0xFF475569);
      textColor = const Color(0xFF334155);
    }

    return NavigationDrawerDestination(
      icon: Icon(icon, color: iconColor),
      label: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              fontSize: 14,
            ),
          ),
          if (!isAllowed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
              child: const Row(
                children: [
                  Icon(Icons.lock, size: 10, color: Colors.grey),
                  SizedBox(width: 2),
                  Text('Locked', style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUpdateBanner(BuildContext context, AppProvider provider) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF6366F1),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.system_update_alt, color: Colors.white, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '🚀 DineDesk POS Update Available (v${provider.latestAppVersion})',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  provider.appReleaseNotes.isNotEmpty
                      ? provider.appReleaseNotes
                      : 'A new version of DineDesk offline terminal is available on the server.',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF4F46E5),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Update Application', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _showUpdateDialog(context, provider),
          ),
        ],
      ),
    );
  }

  void _showUpdateDialog(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.system_update, color: Color(0xFF6366F1)),
            const SizedBox(width: 8),
            Text('Update Available: v${provider.latestAppVersion}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Installed Version: v${provider.currentAppVersion}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Latest Server Version: v${provider.latestAppVersion}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('What\'s New:'),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                provider.appReleaseNotes.isNotEmpty ? provider.appReleaseNotes : 'Bug fixes and performance improvements.',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Later'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
            icon: const Icon(Icons.download, color: Colors.white),
            label: const Text('Download & Update Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(ctx);
              final Uri url = Uri.parse(provider.appDownloadUrl);
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              } else {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Download link: ${provider.appDownloadUrl}')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

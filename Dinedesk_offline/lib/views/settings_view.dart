import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _gstController;
  late TextEditingController _addressController;
  late TextEditingController _currencyCodeController;
  late TextEditingController _currencySymbolController;
  late TextEditingController _taxController;
  late TextEditingController _customColorController;
  late TextEditingController _customPaymentController;
  late TextEditingController _headerMsgController;
  late TextEditingController _footerMsgController;

  late TextEditingController _openingTimeController;
  late TextEditingController _closingTimeController;
  late TextEditingController _openingCashController;

  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isChangingPassword = false;

  late String _selectedColor;
  late bool _bypassKitchen;
  late List<String> _paymentMethods;
  late bool _kotEnabled;
  late List<Map<String, dynamic>> _kotStationsList;

  final List<Map<String, String>> _themePresets = [
    {'name': 'Sunset Orange', 'hex': '#f97316', 'color': '0xFFF97316'},
    {'name': 'Crimson Red', 'hex': '#ef4444', 'color': '0xFFEF4444'},
    {'name': 'Emerald Green', 'hex': '#10b981', 'color': '0xFF10B981'},
    {'name': 'Royal Blue', 'hex': '#3b82f6', 'color': '0xFF3B82F6'},
    {'name': 'Deep Purple', 'hex': '#8b5cf6', 'color': '0xFF8B5CF6'},
    {'name': 'Rose Pink', 'hex': '#ec4899', 'color': '0xFFEC4899'},
    {'name': 'Charcoal Dark', 'hex': '#1e293b', 'color': '0xFF1E293B'},
  ];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _nameController = TextEditingController(text: provider.restaurantName);
    _phoneController = TextEditingController(text: provider.restaurantPhone);
    _emailController = TextEditingController(text: provider.restaurantEmail);
    _gstController = TextEditingController(text: provider.gstTaxNumber);
    _addressController = TextEditingController(text: provider.completeAddress);
    _currencyCodeController = TextEditingController(text: provider.currencyCode);
    _currencySymbolController = TextEditingController(text: provider.currencySymbol);
    _taxController = TextEditingController(text: provider.taxPercentage.toString());
    _customColorController = TextEditingController(text: provider.themeColor);
    _customPaymentController = TextEditingController();
    _headerMsgController = TextEditingController(text: provider.receiptHeaderMessage);
    _footerMsgController = TextEditingController(text: provider.receiptFooterMessage);

    _openingTimeController = TextEditingController(text: provider.openingTime);
    _closingTimeController = TextEditingController(text: provider.closingTime);
    _openingCashController = TextEditingController(text: provider.openingCash.toStringAsFixed(2));

    _selectedColor = provider.themeColor;
    _bypassKitchen = provider.bypassKitchen;
    _paymentMethods = List.from(provider.availablePaymentMethods);

    Map<String, dynamic>? ks = provider.kotSettings;
    _kotEnabled = ks?['enabled'] == true || ks?['enabled'] == 1 || ks?['enabled'] == '1' || ks?['enabled'] == 'true';
    _kotStationsList = [];
    if (ks?['stations'] != null && ks!['stations'] is List) {
      for (var st in (ks['stations'] as List)) {
        if (st is Map) {
          _kotStationsList.add({
            'name': st['name']?.toString() ?? 'Station',
            'is_all': st['is_all'] == true || st['is_all'] == 1 || st['is_all'] == '1' || st['is_all'] == 'true',
            'category_ids': (st['category_ids'] as List? ?? []).map((id) => int.tryParse(id.toString()) ?? 0).toList(),
          });
        }
      }
    }
  }

  Future<void> _saveAllSettings() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    await provider.updateRestaurantSettings(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      gst: _gstController.text.trim(),
      address: _addressController.text.trim(),
      currencyCode: _currencyCodeController.text.trim(),
      currencySymbol: _currencySymbolController.text.trim(),
      taxPercentage: double.tryParse(_taxController.text.trim()) ?? 0.0,
      themeColor: _selectedColor,
      paymentMethods: _paymentMethods,
      bypassKitchen: _bypassKitchen,
      headerMsg: _headerMsgController.text.trim(),
      footerMsg: _footerMsgController.text.trim(),
      openingTime: _openingTimeController.text.trim(),
      closingTime: _closingTimeController.text.trim(),
      openingCash: double.tryParse(_openingCashController.text.trim()) ?? 0.0,
      kotSettings: {
        'enabled': _kotEnabled,
        'stations': _kotStationsList,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: LayoutBuilder(
        builder: (context, constraints) {
          double cardWidth;
          if (constraints.maxWidth > 1100) {
            cardWidth = (constraints.maxWidth - 32 - 32) / 3;
          } else if (constraints.maxWidth > 700) {
            cardWidth = (constraints.maxWidth - 32 - 16) / 2;
          } else {
            cardWidth = constraints.maxWidth - 32;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Settings & Configurations',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Select a settings card to configure restaurant profile, payments, taxes, and system workflows.',
                          style: TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Cards Grid
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    // 1. Restaurant Profile Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Restaurant Profile',
                        description: 'Manage name, phone, email, GST tax ID, and address.',
                        icon: Icons.store,
                        iconBgColor: Colors.orange.shade50,
                        iconColor: Colors.deepOrange,
                        statusBadge: _buildBadgeText(provider.restaurantName.isNotEmpty ? provider.restaurantName : 'Configured'),
                        onTap: () => _openProfileModal(context),
                      ),
                    ),

                    // 2. Financial & Tax Settings Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Financials & Tax',
                        description: 'Currency code, symbol, and order tax percentage.',
                        icon: Icons.attach_money,
                        iconBgColor: Colors.green.shade50,
                        iconColor: Colors.green.shade700,
                        statusBadge: _buildBadgeText('${provider.currencySymbol} (${provider.currencyCode}) • ${provider.taxPercentage}% Tax'),
                        onTap: () => _openFinancialsModal(context),
                      ),
                    ),

                    // 3. QR Menu Theme Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'QR Menu Theme',
                        description: 'Branding accent color for digital QR code customer ordering.',
                        icon: Icons.palette,
                        iconBgColor: Colors.purple.shade50,
                        iconColor: Colors.purple.shade700,
                        statusBadge: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: _parseColor(_selectedColor),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(_selectedColor, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87)),
                          ],
                        ),
                        onTap: () => _openThemeModal(context),
                      ),
                    ),

                    // 4. Payment Methods Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Payment Methods',
                        description: 'Configure POS checkout options like Cash, Card, EasyPaisa, etc.',
                        icon: Icons.payment,
                        iconBgColor: Colors.blue.shade50,
                        iconColor: Colors.blue.shade700,
                        statusBadge: _buildBadgeText('${_paymentMethods.length} Methods active'),
                        onTap: () => _openPaymentMethodsModal(context),
                      ),
                    ),

                    // 5. Kitchen Workflow Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Kitchen Workflow',
                        description: 'Bypass KDS display to complete orders straight from POS.',
                        icon: Icons.kitchen,
                        iconBgColor: Colors.amber.shade50,
                        iconColor: Colors.amber.shade900,
                        statusBadge: _buildBadgeText(_bypassKitchen ? '⚡ Bypass KDS Active' : '🍳 Standard KDS Mode'),
                        onTap: () => _openKitchenWorkflowModal(context),
                      ),
                    ),

                    // 6. Operating Hours Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Operating Hours & Shifts',
                        description: 'Business hours, overnight shift cutoff, and opening float cash.',
                        icon: Icons.access_time_filled,
                        iconBgColor: Colors.teal.shade50,
                        iconColor: Colors.teal.shade700,
                        statusBadge: _buildBadgeText('${_openingTimeController.text} - ${_closingTimeController.text}'),
                        onTap: () => _openOperatingHoursModal(context),
                      ),
                    ),

                    // 7. Receipt Settings Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Receipt Settings',
                        description: 'Customize header greeting and footer thank-you message on receipts.',
                        icon: Icons.receipt,
                        iconBgColor: Colors.indigo.shade50,
                        iconColor: Colors.indigo.shade700,
                        statusBadge: _buildBadgeText('Custom Printed'),
                        onTap: () => _openReceiptModal(context),
                      ),
                    ),

                    // 8. Security & Credentials Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Security & Password',
                        description: 'Update cashier / manager terminal access credentials.',
                        icon: Icons.security,
                        iconBgColor: Colors.red.shade50,
                        iconColor: Colors.red.shade700,
                        statusBadge: _buildBadgeText('Account Password'),
                        onTap: () => _openSecurityModal(context),
                      ),
                    ),

                    // 9. Multi-KOT Stations Card
                    SizedBox(
                      width: cardWidth,
                      child: _buildSettingOptionCard(
                        title: 'Kitchen Stations & KOT',
                        description: 'Multi-printer routing and custom menu category KOT split.',
                        icon: Icons.print_rounded,
                        iconBgColor: Colors.cyan.shade50,
                        iconColor: Colors.cyan.shade800,
                        statusBadge: _buildBadgeText(_kotEnabled ? '${_kotStationsList.length} Stations' : 'Single KOT'),
                        onTap: () => _openKotStationsModal(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildBadgeText(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black87),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      String cleanHex = hex.replaceAll('#', '');
      if (cleanHex.length == 6) {
        cleanHex = 'FF$cleanHex';
      }
      return Color(int.parse('0x$cleanHex'));
    } catch (_) {
      return Colors.deepOrange;
    }
  }

  Widget _buildSettingOptionCard({
    required String title,
    required String description,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required Widget statusBadge,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 0.5,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 2),
                        statusBadge,
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.3),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Configure',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: iconColor),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.tune, size: 14, color: iconColor),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModalContainer({
    required String title,
    required IconData icon,
    required List<Widget> children,
    required VoidCallback onSave,
  }) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: EdgeInsets.zero,
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Modal Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                children: [
                  Icon(icon, color: Colors.deepOrange, size: 22),
                  const SizedBox(width: 10),
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Modal Body
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              ),
            ),

            // Modal Footer Actions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF97316),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () {
                      onSave();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✓ Settings updated successfully!'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
          ),
        ),
      ],
    );
  }

  // --- Modal Openers ---

  // 1. Profile Modal
  void _openProfileModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModalContainer(
        title: 'Restaurant Profile',
        icon: Icons.store,
        onSave: () async {
          setState(() {});
          await _saveAllSettings();
        },
        children: [
          const Text('Restaurant Logo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Icon(Icons.restaurant, color: Colors.deepOrange, size: 28),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black87,
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.upload_file, size: 16),
                    label: const Text('Choose File', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Logo file picker ready!'), duration: Duration(seconds: 1)),
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  const Text('Upload image (PNG, JPG) up to 2MB.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField('Restaurant Name', _nameController, 'e.g. Sandwich Ship'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildTextField('Phone Number', _phoneController, '03262245045')),
              const SizedBox(width: 12),
              Expanded(child: _buildTextField('Email Address', _emailController, 'sandwichship@gmail.com')),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField('GST / Tax Number', _gstController, 'e.g. GST-123456'),
          const SizedBox(height: 12),
          _buildTextField('Complete Address', _addressController, 'Address...', maxLines: 2),
        ],
      ),
    );
  }

  // 2. Financials Modal
  void _openFinancialsModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModalContainer(
        title: 'Financial Settings',
        icon: Icons.attach_money,
        onSave: () async {
          setState(() {});
          await _saveAllSettings();
        },
        children: [
          _buildTextField('Currency Code', _currencyCodeController, 'PKR'),
          const SizedBox(height: 12),
          _buildTextField('Currency Symbol', _currencySymbolController, 'Rs'),
          const SizedBox(height: 12),
          _buildTextField('Tax Percentage (%)', _taxController, '0.00'),
        ],
      ),
    );
  }

  // 3. Theme Modal
  void _openThemeModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return _buildModalContainer(
            title: 'QR Digital Menu Theme Color',
            icon: Icons.palette,
            onSave: () async {
              setState(() {});
              await _saveAllSettings();
            },
            children: [
              const Text('Choose a primary brand color theme for your table QR ordering web page.', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _themePresets.map((preset) {
                  bool isSelected = _selectedColor.toLowerCase() == preset['hex']!.toLowerCase();
                  Color col = Color(int.parse(preset['color']!));

                  return ChoiceChip(
                    label: Text(preset['name']!),
                    selected: isSelected,
                    avatar: CircleAvatar(backgroundColor: col, radius: 8),
                    selectedColor: col.withOpacity(0.2),
                    side: BorderSide(color: isSelected ? col : Colors.grey.shade300, width: isSelected ? 2 : 1),
                    onSelected: (val) {
                      setModalState(() {
                        _selectedColor = preset['hex']!;
                        _customColorController.text = preset['hex']!;
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text('Custom Hex Color: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 130,
                    child: TextField(
                      controller: _customColorController,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onChanged: (val) {
                        setModalState(() => _selectedColor = val);
                      },
                    ),
                  ),
                ],
              )
            ],
          );
        },
      ),
    );
  }

  // 4. Payment Methods Modal
  void _openPaymentMethodsModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return _buildModalContainer(
            title: 'Payment Methods (POS Terminal)',
            icon: Icons.payment,
            onSave: () async {
              setState(() {});
              await _saveAllSettings();
            },
            children: [
              const Text('Configure active payment methods available at POS checkout.', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _paymentMethods.map((pm) {
                  return Chip(
                    label: Text(pm, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey.shade300),
                    deleteIcon: const Icon(Icons.cancel, size: 16, color: Colors.red),
                    onDeleted: () {
                      setModalState(() {
                        _paymentMethods.remove(pm);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customPaymentController,
                      decoration: InputDecoration(
                        hintText: 'Add method (e.g. EasyPaisa, JazzCash)',
                        hintStyle: const TextStyle(fontSize: 12),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      String txt = _customPaymentController.text.trim();
                      if (txt.isNotEmpty && !_paymentMethods.contains(txt)) {
                        setModalState(() {
                          _paymentMethods.add(txt);
                          _customPaymentController.clear();
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // 5. Kitchen Workflow Modal
  void _openKitchenWorkflowModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return _buildModalContainer(
            title: 'Kitchen Workflow Settings',
            icon: Icons.kitchen,
            onSave: () async {
              setState(() {});
              await _saveAllSettings();
            },
            children: [
              if (_bypassKitchen)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.flash_on, color: Colors.deepOrange, size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          '⚡ Bypass Kitchen Module Active. Orders bypass KDS and can be completed directly.',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFFF97316),
                title: const Text('Bypass Kitchen Module', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text(
                  'If enabled, the cashier/owner can manually mark orders as Preparing, Ready, and Completed directly from the POS or Orders screen without requiring a Kitchen Display.',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                value: _bypassKitchen,
                onChanged: (val) => setModalState(() => _bypassKitchen = val),
              ),
            ],
          );
        },
      ),
    );
  }

  // 6. Operating Hours Modal
  void _openOperatingHoursModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModalContainer(
        title: 'Operating Hours & Shifts',
        icon: Icons.access_time_filled,
        onSave: () async {
          setState(() {});
          await _saveAllSettings();
        },
        children: [
          const Text(
            'Set your daily opening and closing hours. Overnight shifts automatically group sales under the correct operational business day.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildTextField('Opening Time', _openingTimeController, '11:00')),
              const SizedBox(width: 12),
              Expanded(child: _buildTextField('Closing Time', _closingTimeController, '04:00')),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField('Opening Float Cash (Rs)', _openingCashController, '0.00'),
        ],
      ),
    );
  }

  // 7. Receipt Settings Modal
  void _openReceiptModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _buildModalContainer(
        title: 'Receipt Header & Footer',
        icon: Icons.receipt,
        onSave: () async {
          setState(() {});
          await _saveAllSettings();
        },
        children: [
          _buildTextField('Receipt Header Message', _headerMsgController, 'e.g. Welcome to Sandwich Ship!'),
          const SizedBox(height: 14),
          _buildTextField('Receipt Footer Message', _footerMsgController, 'e.g. Thank you for dining with us!'),
        ],
      ),
    );
  }

  // 8. Security Modal
  void _openSecurityModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final provider = Provider.of<AppProvider>(context, listen: false);

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            contentPadding: EdgeInsets.zero,
            content: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.security, color: Colors.deepOrange, size: 22),
                        const SizedBox(width: 10),
                        const Text('Change Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Update terminal cashier/manager account login password.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _currentPassController,
                          obscureText: _obscureCurrent,
                          decoration: InputDecoration(
                            labelText: 'Current Password',
                            isDense: true,
                            prefixIcon: const Icon(Icons.lock_outline, size: 18),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureCurrent ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                              onPressed: () => setModalState(() => _obscureCurrent = !_obscureCurrent),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _newPassController,
                          obscureText: _obscureNew,
                          decoration: InputDecoration(
                            labelText: 'New Password',
                            isDense: true,
                            prefixIcon: const Icon(Icons.lock_reset, size: 18),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                              onPressed: () => setModalState(() => _obscureNew = !_obscureNew),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirmPassController,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                            labelText: 'Confirm New Password',
                            isDense: true,
                            prefixIcon: const Icon(Icons.check_circle_outline, size: 18),
                            suffixIcon: IconButton(
                              icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                              onPressed: () => setModalState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                      border: Border(top: BorderSide(color: Colors.grey.shade200)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: _isChangingPassword
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.key, size: 16),
                          label: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.bold)),
                          onPressed: _isChangingPassword
                              ? null
                              : () async {
                                  String curr = _currentPassController.text.trim();
                                  String np = _newPassController.text.trim();
                                  String cp = _confirmPassController.text.trim();

                                  if (curr.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter current password'), backgroundColor: Colors.amber));
                                    return;
                                  }
                                  if (np.length < 6) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New password must be at least 6 characters'), backgroundColor: Colors.amber));
                                    return;
                                  }
                                  if (np != cp) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New passwords do not match'), backgroundColor: Colors.amber));
                                    return;
                                  }

                                  setModalState(() => _isChangingPassword = true);
                                  try {
                                    var res = await provider.changePassword(curr, np);
                                    if (res['success'] == true || res['status'] == 'success') {
                                      _currentPassController.clear();
                                      _newPassController.clear();
                                      _confirmPassController.clear();
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('✓ ${res['message'] ?? 'Password updated successfully!'}'), backgroundColor: Colors.green),
                                        );
                                      }
                                    } else {
                                      throw Exception(res['message'] ?? 'Failed to update password');
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}'), backgroundColor: Colors.red),
                                      );
                                    }
                                  } finally {
                                    if (mounted) setModalState(() => _isChangingPassword = false);
                                  }
                                },
                        ),
                      ],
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

  // 9. Multi KOT Stations Modal
  void _openKotStationsModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final provider = Provider.of<AppProvider>(context);

          return _buildModalContainer(
            title: 'Kitchen Printers & Multi-KOT',
            icon: Icons.print_rounded,
            onSave: () async {
              setState(() {});
              await _saveAllSettings();
            },
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: const Color(0xFFF97316),
                title: const Text('Enable Multi-Station KOT Printing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text(
                  'Split and print separate KOT tickets for different menu categories across stations.',
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
                value: _kotEnabled,
                onChanged: (val) => setModalState(() => _kotEnabled = val),
              ),
              if (_kotEnabled) ...[
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Kitchen Printers / Stations:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Station', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      onPressed: () => _showAddStationDialog(context, provider, setModalState),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_kotStationsList.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                    child: const Text('No custom stations added yet. Default single KOT will be printed.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  )
                else
                  ..._kotStationsList.asMap().entries.map((entry) {
                    int idx = entry.key;
                    var st = entry.value;
                    String stName = st['name'];
                    bool isAll = st['is_all'] == true;
                    List catIds = st['category_ids'] as List;
                    List<String> catNames = [];
                    if (isAll) {
                      catNames = ['All Menu Categories'];
                    } else {
                      for (var cid in catIds) {
                        try {
                          var cat = provider.categories.firstWhere((c) => c.id == cid);
                          catNames.add(cat.name);
                        } catch (_) {}
                      }
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.soup_kitchen_outlined, color: Colors.deepOrange, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(stName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(
                                  catNames.isEmpty ? 'No categories assigned' : 'Items: ${catNames.join(', ')}',
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                            onPressed: () {
                              setModalState(() {
                                _kotStationsList.removeAt(idx);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ],
          );
        },
      ),
    );
  }

  void _showAddStationDialog(BuildContext context, AppProvider provider, StateSetter setModalState) {
    final nameCtrl = TextEditingController();
    bool isAll = false;
    Set<int> selectedCatIds = {};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Add Kitchen Printer / Station', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Station Name (e.g. Bar, Main Kitchen, Drinks)',
                        isDense: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('All Categories (Print All Items)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      value: isAll,
                      onChanged: (val) {
                        setDialogState(() => isAll = val ?? false);
                      },
                    ),
                    if (!isAll) ...[
                      const Text('Select assigned categories for this station:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const SizedBox(height: 6),
                      ...provider.categories.map((cat) {
                        bool checked = selectedCatIds.contains(cat.id);
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(cat.name, style: const TextStyle(fontSize: 12)),
                          value: checked,
                          onChanged: (val) {
                            setDialogState(() {
                              if (val == true) {
                                selectedCatIds.add(cat.id);
                              } else {
                                selectedCatIds.remove(cat.id);
                              }
                            });
                          },
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                onPressed: () {
                  String name = nameCtrl.text.trim();
                  if (name.isEmpty) return;
                  setModalState(() {
                    _kotStationsList.add({
                      'name': name,
                      'is_all': isAll,
                      'category_ids': selectedCatIds.toList(),
                    });
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Add Station', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'onboarding_view.dart';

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
    _kotEnabled = ks?['enabled'] == true;
    _kotStationsList = [];
    if (ks?['stations'] != null && ks!['stations'] is List) {
      for (var st in (ks['stations'] as List)) {
        if (st is Map) {
          _kotStationsList.add({
            'name': st['name']?.toString() ?? 'Station',
            'is_all': st['is_all'] == true,
            'category_ids': (st['category_ids'] as List? ?? []).map((id) => int.tryParse(id.toString()) ?? 0).toList(),
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Restaurant Profile & Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            const Text('Manage your restaurant details, branding, payment methods, and receipt settings.', style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 20),

            // 1. Restaurant Profile Card
            _buildSectionCard(
              title: 'Restaurant Profile',
              icon: Icons.store,
              children: [
                const Text('Restaurant Logo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.restaurant, color: Colors.deepOrange, size: 32),
                    ),
                    const SizedBox(width: 16),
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
                          icon: const Icon(Icons.upload_file, size: 18),
                          label: const Text('Choose File', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Logo file picker ready!'), duration: Duration(seconds: 1)),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        const Text('Upload a square image (PNG, JPG) up to 2MB.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 16),

                _buildTextField('Restaurant Name', _nameController, 'e.g. Sandwich ship'),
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
                _buildTextField('Complete Address', _addressController, 'N/A', maxLines: 2),
              ],
            ),
            const SizedBox(height: 20),

            // 2. Financial Settings Card
            _buildSectionCard(
              title: 'Financial Settings',
              icon: Icons.attach_money,
              children: [
                Row(
                  children: [
                    Expanded(child: _buildTextField('Currency Code', _currencyCodeController, 'PKR')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('Currency Symbol', _currencySymbolController, 'Rs')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('Tax Percentage (%)', _taxController, '0.00')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 3. QR Digital Menu Theme Color Card
            _buildSectionCard(
              title: 'QR Digital Menu Theme Color',
              icon: Icons.palette,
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
                        setState(() {
                          _selectedColor = preset['hex']!;
                          _customColorController.text = preset['hex']!;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Custom Color Picker: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _customColorController,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onChanged: (val) {
                          setState(() => _selectedColor = val);
                        },
                      ),
                    ),
                  ],
                )
              ],
            ),
            const SizedBox(height: 20),

            // 4. Payment Methods (POS Terminal) Card
            _buildSectionCard(
              title: 'Payment Methods (POS Terminal)',
              icon: Icons.payment,
              children: [
                const Text('Configure available payment options for cashiers on the POS checkout screen.', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                        setState(() {
                          _paymentMethods.remove(pm);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customPaymentController,
                        decoration: InputDecoration(
                          hintText: 'Add payment method (e.g. EasyPaisa, JazzCash, Online)',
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
                      label: const Text('Add Method', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        String txt = _customPaymentController.text.trim();
                        if (txt.isNotEmpty && !_paymentMethods.contains(txt)) {
                          setState(() {
                            _paymentMethods.add(txt);
                            _customPaymentController.clear();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 5. Kitchen Workflow Card
            _buildSectionCard(
              title: 'Kitchen Workflow',
              icon: Icons.kitchen,
              children: [
                if (provider.bypassKitchen || _bypassKitchen)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.flash_on, color: Colors.deepOrange, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '⚡ Bypass Kitchen Module Active (Synced from Web)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Orders bypass the KDS screen and can be managed directly from POS & Orders screen.',
                                style: TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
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
                    'If enabled, the cashier/owner can manually mark orders as Preparing, Ready, and Completed directly from the POS or Orders screen. Useful if you don\'t have a separate kitchen display.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  value: _bypassKitchen,
                  onChanged: (val) => setState(() => _bypassKitchen = val),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 6. Operating Hours & Shift Timings Card
            _buildSectionCard(
              title: 'Operating Hours & Shift Cutoff',
              icon: Icons.access_time_filled,
              children: [
                const Text(
                  'Set your daily opening and closing hours. Overnight shifts (e.g. 11:00 AM to 04:00 AM) automatically keep sales under the correct operational Business Day.',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Opening Time (e.g. 11:00)', _openingTimeController, '11:00')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('Closing Time (e.g. 04:00)', _closingTimeController, '04:00')),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTextField('Opening Float Cash (Rs)', _openingCashController, '0.00')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 7. Receipt Settings Card
            _buildSectionCard(
              title: 'Receipt Settings',
              icon: Icons.receipt,
              children: [
                _buildTextField('Receipt Header Message', _headerMsgController, 'e.g. Welcome to our Restaurant!'),
                const SizedBox(height: 12),
                _buildTextField('Receipt Footer Message', _footerMsgController, 'e.g. Thank you for dining with us!'),
              ],
            ),
            const SizedBox(height: 20),

            // 8. Security & Account Credentials (Change Password) Card
            _buildSectionCard(
              title: 'Security & Account Credentials',
              icon: Icons.security,
              children: [
                const Text('Update your cashier / manager account password for terminal access.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 12),
                TextField(
                  controller: _currentPassController,
                  obscureText: _obscureCurrent,
                  decoration: InputDecoration(
                    labelText: 'Current Password',
                    isDense: true,
                    prefixIcon: const Icon(Icons.lock_outline, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureCurrent ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                      onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _newPassController,
                        obscureText: _obscureNew,
                        decoration: InputDecoration(
                          labelText: 'New Password',
                          isDense: true,
                          prefixIcon: const Icon(Icons.lock_reset, size: 18),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                            onPressed: () => setState(() => _obscureNew = !_obscureNew),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _confirmPassController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password',
                          isDense: true,
                          prefixIcon: const Icon(Icons.check_circle_outline, size: 18),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: Colors.grey),
                            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                          ),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: _isChangingPassword
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.key, size: 16),
                    label: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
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

                            setState(() => _isChangingPassword = true);
                            try {
                              var res = await provider.changePassword(curr, np);
                              if (res['success'] == true || res['status'] == 'success') {
                                _currentPassController.clear();
                                _newPassController.clear();
                                _confirmPassController.clear();
                                if (context.mounted) {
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
                              if (mounted) setState(() => _isChangingPassword = false);
                            }
                          },
                  ),
                )
              ],
            ),
            const SizedBox(height: 20),

            // 9. Multiple KOT Printers / Kitchen Stations Card
            _buildSectionCard(
              title: 'Multiple KOT Printers / Kitchen Stations',
              icon: Icons.print_rounded,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: const Color(0xFFF97316),
                  title: const Text('Enable Multi-Station KOT Printing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text(
                    'Automatically split and print separate KOT tickets for different items/categories (e.g., Bar KOT, Kitchen KOT, Dessert KOT).',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  value: _kotEnabled,
                  onChanged: (val) => setState(() => _kotEnabled = val),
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
                        onPressed: () => _showAddStationDialog(context, provider),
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
                                setState(() {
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
            ),
            const SizedBox(height: 20),

            // Save Changes Main Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text('Save Changes', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: () async {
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

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✓ Restaurant profile, operating hours & KOT settings updated!'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showAddStationDialog(BuildContext context, AppProvider provider) {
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
                  setState(() {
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

  Widget _buildSectionCard({required String title, required IconData icon, required List<Widget> children}) {
    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.deepOrange, size: 22),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
            const Divider(height: 24),
            ...children,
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
}

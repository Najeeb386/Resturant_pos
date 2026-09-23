import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class StaffView extends StatefulWidget {
  const StaffView({super.key});

  @override
  State<StaffView> createState() => _StaffViewState();
}

class _StaffViewState extends State<StaffView> {
  String _searchQuery = '';
  String _selectedRole = 'All Roles';

  final List<String> _roles = const ['All Roles', 'Manager', 'Cashier', 'Chef', 'Waitstaff', 'Rider'];

  void _showAddStaffDialog(BuildContext context, AppProvider provider) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String selectedRole = 'Cashier';
    String selectedShift = 'Morning';
    String selectedStatus = 'Active';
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
                width: 440,
                padding: const EdgeInsets.all(24),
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
                                Icon(Icons.person_add, color: Colors.deepOrange, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'Add Staff Member',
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

                        // Staff Full Name
                        const Text('Full Name', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            hintText: 'e.g. Ali Ahmed',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please enter staff name' : null,
                        ),
                        const SizedBox(height: 14),

                        // Phone Number
                        const Text('Phone Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: '03001234567',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (val) => val == null || val.trim().isEmpty ? 'Please enter phone number' : null,
                        ),
                        const SizedBox(height: 14),

                        // Role & Shift Row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Role', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    value: selectedRole,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    items: ['Manager', 'Cashier', 'Chef', 'Waitstaff', 'Rider'].map((r) {
                                      return DropdownMenuItem(value: r, child: Text(r, style: const TextStyle(fontSize: 13)));
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedRole = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Work Shift', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    value: selectedShift,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    items: ['Morning', 'Evening', 'Night', 'Full Day'].map((s) {
                                      return DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)));
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedShift = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Status Selector
                        const Text('Initial Status', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: selectedStatus,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: ['Active', 'On Leave', 'Inactive'].map((st) {
                            return DropdownMenuItem(value: st, child: Text(st, style: const TextStyle(fontSize: 13)));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setModalState(() => selectedStatus = val);
                          },
                        ),
                        const SizedBox(height: 24),

                        // Add Member Button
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
                                        await provider.addStaffMember(
                                          name: nameCtrl.text.trim(),
                                          role: selectedRole,
                                          phone: phoneCtrl.text.trim(),
                                          shift: selectedShift,
                                          status: selectedStatus,
                                        );

                                        if (context.mounted) {
                                          Navigator.pop(dialogCtx);
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('✓ "${nameCtrl.text.trim()}" added to staff roster!'),
                                              backgroundColor: Colors.green,
                                            ),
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
                            icon: const Icon(Icons.check_circle, color: Colors.white),
                            label: const Text('Save Staff Member', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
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

    // Default fallback initial staff list if database is empty
    List<StaffModel> currentStaffList = provider.staff;
    if (currentStaffList.isEmpty) {
      currentStaffList = [
        StaffModel(id: 1, name: 'Najeeb Manager', role: 'Manager', phone: '03262245045', shift: 'Morning', status: 'Active'),
        StaffModel(id: 2, name: 'John Cashier', role: 'Cashier', phone: '03001234567', shift: 'Morning', status: 'Active'),
        StaffModel(id: 3, name: 'Sarah Chef', role: 'Chef', phone: '03009876543', shift: 'Evening', status: 'Active'),
        StaffModel(id: 4, name: 'Alex Waiter', role: 'Waitstaff', phone: '03112223334', shift: 'Evening', status: 'Active'),
        StaffModel(id: 5, name: 'Tariq Rider', role: 'Rider', phone: '03451122334', shift: 'Night', status: 'Active'),
      ];
    }

    List<StaffModel> filteredStaff = currentStaffList.where((member) {
      bool matchesSearch = member.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          member.phone.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesRole = _selectedRole == 'All Roles' || member.role == _selectedRole;
      return matchesSearch && matchesRole;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddStaffDialog(context, provider),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Add Staff', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Top Header Summary Bar
          Container(
            padding: const EdgeInsets.all(20),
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
                          Text(
                            '${provider.restaurantName} Staff Roster',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Manage restaurant team members, shifts, roles, and shift attendance.',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      onPressed: () => _showAddStaffDialog(context, provider),
                      icon: const Icon(Icons.person_add, size: 18, color: Colors.white),
                      label: const Text('+ Add Staff', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search & Filter Row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search staff by name or phone...',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedRole,
                          icon: const Icon(Icons.filter_list, size: 18, color: Colors.deepOrange),
                          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedRole = val);
                          },
                          items: _roles.map((r) {
                            return DropdownMenuItem(value: r, child: Text(r));
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Staff Cards List
          Expanded(
            child: filteredStaff.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isNotEmpty || _selectedRole != 'All Roles'
                              ? 'No staff members found matching filter.'
                              : 'No staff members added to roster.',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                          onPressed: () => _showAddStaffDialog(context, provider),
                          icon: const Icon(Icons.person_add, color: Colors.white),
                          label: const Text('Add Staff Member', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredStaff.length,
                    itemBuilder: (context, index) {
                      final staff = filteredStaff[index];

                      Color roleColor;
                      switch (staff.role) {
                        case 'Manager':
                          roleColor = Colors.purple;
                          break;
                        case 'Chef':
                          roleColor = Colors.deepOrange;
                          break;
                        case 'Cashier':
                          roleColor = Colors.blue;
                          break;
                        case 'Waitstaff':
                          roleColor = Colors.teal;
                          break;
                        case 'Rider':
                          roleColor = Colors.amber.shade900;
                          break;
                        default:
                          roleColor = Colors.grey.shade700;
                      }

                      bool isActive = staff.status == 'Active';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor: roleColor.withOpacity(0.1),
                            child: Icon(Icons.person, color: roleColor, size: 24),
                          ),
                          title: Row(
                            children: [
                              Text(staff.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: roleColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  staff.role,
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: roleColor),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Icon(Icons.phone, size: 12, color: Colors.grey.shade500),
                                const SizedBox(width: 4),
                                Text(staff.phone, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                const SizedBox(width: 12),
                                Icon(Icons.access_time, size: 12, color: Colors.grey.shade500),
                                const SizedBox(width: 4),
                                Text('Shift: ${staff.shift}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                              ],
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isActive ? Colors.green.shade50 : Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isActive ? Colors.green.shade200 : Colors.red.shade200),
                                ),
                                child: Text(
                                  staff.status,
                                  style: TextStyle(
                                    color: isActive ? Colors.green.shade800 : Colors.red.shade800,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                tooltip: 'Remove Staff',
                                onPressed: () async {
                                  bool confirm = await showDialog(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Remove Staff Member?'),
                                      content: Text('Are you sure you want to remove "${staff.name}" from the roster?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Remove', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  ) ?? false;

                                  if (confirm) {
                                    await provider.deleteStaffMember(staff.id);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Staff member removed'), backgroundColor: Colors.red),
                                      );
                                    }
                                  }
                                },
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
    );
  }
}

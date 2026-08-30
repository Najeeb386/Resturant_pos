import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/models.dart';

class ThreeDStudioView extends StatefulWidget {
  const ThreeDStudioView({super.key});

  @override
  State<ThreeDStudioView> createState() => _ThreeDStudioViewState();
}

class _ThreeDStudioViewState extends State<ThreeDStudioView> {
  int _creationOption = 0; // 0 = Guided AI Scanner, 1 = Direct 3D Upload
  int? _selectedMenuItemId;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final menuItems = provider.menuItems;

    if (_selectedMenuItemId == null && menuItems.isNotEmpty) {
      _selectedMenuItemId = menuItems.first.id;
    }

    MenuItem? selectedItem;
    try {
      selectedItem = menuItems.firstWhere((item) => item.id == _selectedMenuItemId);
    } catch (_) {
      selectedItem = menuItems.isNotEmpty ? menuItems.first : null;
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Dark Hero Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1C1A), Color(0xFF0F172A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade900.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.amber.shade600, width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.auto_awesome, color: Colors.amber, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'AI Photogrammetry & AR Studio',
                                style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '3D Food Menu Creator',
                          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Upload 360° angle photos of your restaurant dishes. Our AI engine will automatically generate interactive 3D models and project them live on customers\' dining tables in Augmented Reality!',
                          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.blueGrey.shade800),
                    ),
                    child: Column(
                      children: [
                        Text('${menuItems.length} / ${menuItems.length}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 22)),
                        const SizedBox(height: 2),
                        const Text('3D MODELS READY', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Content Section
            LayoutBuilder(
              builder: (context, constraints) {
                bool isWide = constraints.maxWidth >= 900;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _buildCreationSteps(context, provider, menuItems)),
                          const SizedBox(width: 16),
                          Expanded(flex: 4, child: _buildActivePreview(selectedItem, provider)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildCreationSteps(context, provider, menuItems),
                          const SizedBox(height: 16),
                          _buildActivePreview(selectedItem, provider),
                        ],
                      );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreationSteps(BuildContext context, AppProvider provider, List<MenuItem> menuItems) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1
          _stepHeader('1', 'Select Restaurant Menu Item'),
          const SizedBox(height: 10),
          menuItems.isEmpty
              ? const Text('No menu items available.', style: TextStyle(color: Colors.grey))
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: _selectedMenuItemId,
                      items: menuItems.map((item) {
                        return DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(
                            '${item.name} - ${provider.currencySymbol} :${item.price.toStringAsFixed(2)} ✓ (3D Active)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMenuItemId = val);
                      },
                    ),
                  ),
                ),
          const SizedBox(height: 24),

          // Step 2
          _stepHeader('2', 'Choose 3D Model Creation Method'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _creationOption = 0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _creationOption == 0 ? Colors.amber.shade50 : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _creationOption == 0 ? Colors.amber.shade600 : Colors.grey.shade300, width: _creationOption == 0 ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.amber.shade100, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, color: Colors.amber, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Option A: Guided AI Scanner', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              Text('Snap 360° photos with guided camera', style: TextStyle(color: Colors.grey, fontSize: 10)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _creationOption = 1),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _creationOption == 1 ? Colors.amber.shade50 : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _creationOption == 1 ? Colors.amber.shade600 : Colors.grey.shade300, width: _creationOption == 1 ? 2 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.blue.shade100, shape: BoxShape.circle),
                          child: const Icon(Icons.view_in_ar, color: Colors.blue, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Option B: Direct 3D Upload', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              Text('Upload custom .glb / .gltf file', style: TextStyle(color: Colors.grey, fontSize: 10)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Photo capture view
          if (_creationOption == 0) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Capture 360° angle photos using live camera or upload photo files.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.linked_camera, size: 16, color: Colors.white),
                  label: const Text('Launch Guided Camera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('📷 Guided camera ready for 360° Dish scanning!'), backgroundColor: Colors.deepOrange),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
              children: [
                _photoBox('Front View', Icons.camera_alt_outlined),
                _photoBox('45° Top Angle', Icons.aspect_ratio),
                _photoBox('Left Side', Icons.swipe_left),
                _photoBox('Right Side', Icons.swipe_right),
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
              ),
              child: Column(
                children: [
                  const Icon(Icons.cloud_upload_outlined, size: 48, color: Colors.deepOrange),
                  const SizedBox(height: 10),
                  const Text('Upload 3D Mesh (.glb / .gltf)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Text('Drag and drop 3D file or click to browse.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                    onPressed: () {},
                    child: const Text('Browse 3D File', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActivePreview(MenuItem? item, AppProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.view_in_ar, color: Colors.amber, size: 20),
                  SizedBox(width: 6),
                  Text('Active 3D Dish Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10)),
                child: Text('3D Mesh Ready', style: TextStyle(color: Colors.green.shade800, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3D Viewport Box
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF090D16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.threed_rotation, color: Colors.amber, size: 56),
                    const SizedBox(height: 8),
                    Text(item?.name ?? 'No Dish Selected', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                Positioned(
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.refresh, color: Colors.amber, size: 12),
                        SizedBox(width: 4),
                        Text('Click for Full 360° Stage', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(item?.name ?? 'Select Dish', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text(item?.description ?? 'Delicious restaurant dish ready for customer AR 3D preview.', style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 8),
          Text(
            '${provider.currencySymbol} :${item?.price.toStringAsFixed(2) ?? '0.00'}',
            style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _stepHeader(String num, String title) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: Colors.amber,
          child: Text(num, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _photoBox(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 24),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 26,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              onPressed: () {},
              child: const Text('Snap Live', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

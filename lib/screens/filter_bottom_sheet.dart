import 'package:flutter/material.dart';

class FilterBottomSheet extends StatefulWidget {
  final Map<String, dynamic> activeFilters;
  const FilterBottomSheet({Key? key, required this.activeFilters}) : super(key: key);

  @override
  _FilterBottomSheetState createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late List<String> _selectedFilters;
  late int _minGuests;
  late RangeValues _priceRange;
  late String _sortBy;
  late String _openTime;

  // Filter data
  final List<Map<String, dynamic>> _categories = [
    {'label': 'Hải Sản',    'icon': Icons.set_meal},
    {'label': 'Đặc Sản',   'icon': Icons.local_dining},
    {'label': 'Bar/Pub',   'icon': Icons.local_bar},
    {'label': 'Sang Trọng','icon': Icons.workspace_premium},
    {'label': 'Bình Dân',  'icon': Icons.rice_bowl},
    {'label': 'Ăn Sáng',   'icon': Icons.breakfast_dining},
    {'label': 'Lãng Mạn',  'icon': Icons.favorite_border},
    {'label': 'Ngoài trời','icon': Icons.deck},
  ];

  final List<String> _sortOptions = ['Đánh giá', 'Khoảng cách', 'Giá tăng dần', 'Giá giảm dần', 'Phổ biến nhất'];
  final List<String> _openTimes = ['Bất kỳ', 'Đang mở cửa', 'Mở cửa tối', 'Mở cửa sáng'];
  final List<Map<String, dynamic>> _amenities = [
    {'label': 'Wifi miễn phí', 'icon': Icons.wifi},
    {'label': 'Chỗ đỗ xe',     'icon': Icons.local_parking},
    {'label': 'Máy lạnh',      'icon': Icons.ac_unit},
    {'label': 'Phòng VIP',     'icon': Icons.workspace_premium},
    {'label': 'View biển',     'icon': Icons.beach_access},
    {'label': 'Quầy Bar',      'icon': Icons.local_bar},
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilters = List<String>.from(widget.activeFilters['tags'] ?? []);
    _minGuests = widget.activeFilters['minGuests'] ?? 1;
    _priceRange = widget.activeFilters['priceRange'] ?? const RangeValues(0, 2000);
    _sortBy = widget.activeFilters['sortBy'] ?? 'Đánh giá';
    _openTime = widget.activeFilters['openTime'] ?? 'Bất kỳ';
  }

  void _toggleFilter(String filter) {
    setState(() {
      if (_selectedFilters.contains(filter)) {
        _selectedFilters.remove(filter);
      } else {
        _selectedFilters.add(filter);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.close, size: 22),
                  ),
                  const Text('Bộ lọc tìm kiếm',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  GestureDetector(
                    onTap: () => setState(() {
                      _selectedFilters.clear();
                      _minGuests = 1;
                      _priceRange = const RangeValues(0, 2000);
                      _sortBy = 'Đánh giá';
                      _openTime = 'Bất kỳ';
                    }),
                    child: const Text('Xóa tất cả',
                        style: TextStyle(color: Color(0xFFA34D37),
                            fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ],
              ),
            ),
            const Divider(height: 20),

            // Content
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // ── Sort ─────────────────────────────
                  _sectionTitle('Sắp xếp theo'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _sortOptions.map((s) => _choiceChip(
                      s, _sortBy == s,
                      () => setState(() => _sortBy = s),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Category ─────────────────────────
                  _sectionTitle('Loại hình ẩm thực'),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    children: _categories.map((cat) {
                      final selected = _selectedFilters.contains(cat['label']);
                      return GestureDetector(
                        onTap: () => _toggleFilter(cat['label'] as String),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFFFDECE9) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? const Color(0xFFA34D37) : Colors.grey[200]!,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(cat['icon'] as IconData,
                                  color: selected ? const Color(0xFFA34D37) : Colors.grey[600],
                                  size: 22),
                              const SizedBox(height: 4),
                              Text(cat['label'] as String,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? const Color(0xFFA34D37) : Colors.grey[700],
                                  )),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Price range ───────────────────────
                  _sectionTitle('Khoảng giá (nghìn đồng/người)'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_priceRange.start.toInt()}k',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFA34D37))),
                      Text('${_priceRange.end.toInt()}k',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFA34D37))),
                    ],
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 0, max: 2000,
                    divisions: 20,
                    activeColor: const Color(0xFFA34D37),
                    inactiveColor: Colors.grey[200],
                    onChanged: (v) => setState(() => _priceRange = v),
                  ),
                  const SizedBox(height: 16),

                  // ── Number of guests ──────────────────
                  _sectionTitle('Số lượng khách tối thiểu'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [1, 2, 3, 4, 5, 6].map((n) => GestureDetector(
                      onTap: () => setState(() => _minGuests = n),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: _minGuests == n ? const Color(0xFFA34D37) : Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            n == 6 ? '6+' : '$n',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _minGuests == n ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Open time ────────────────────────
                  _sectionTitle('Giờ mở cửa'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: _openTimes.map((t) => _choiceChip(
                      t, _openTime == t,
                      () => setState(() => _openTime = t),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),

                  // ── Amenities ────────────────────────
                  _sectionTitle('Tiện ích'),
                  const SizedBox(height: 12),
                  ..._amenities.map((a) {
                    final selected = _selectedFilters.contains(a['label']);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFFDECE9) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(a['icon'] as IconData,
                            color: selected ? const Color(0xFFA34D37) : Colors.grey, size: 20),
                      ),
                      title: Text(a['label'] as String,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      trailing: Checkbox(
                        value: selected,
                        onChanged: (_) => _toggleFilter(a['label'] as String),
                        activeColor: const Color(0xFFA34D37),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      onTap: () => _toggleFilter(a['label'] as String),
                    );
                  }).toList(),

                  const SizedBox(height: 24),
                ],
              ),
            ),

            // Apply button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                    blurRadius: 12, offset: const Offset(0, -4))],
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Row(
                children: [
                  if (_selectedFilters.isNotEmpty) ...[
                    Text('${_selectedFilters.length} bộ lọc đang dùng',
                        style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, {
                        'tags': _selectedFilters,
                        'minGuests': _minGuests,
                        'priceRange': _priceRange,
                        'sortBy': _sortBy,
                        'openTime': _openTime,
                      }),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA34D37),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        _selectedFilters.isEmpty
                            ? 'Xem tất cả nhà hàng'
                            : 'Áp dụng (${_selectedFilters.length} bộ lọc)',
                        style: const TextStyle(color: Colors.white,
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15));

  Widget _choiceChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFDECE9) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? const Color(0xFFA34D37) : Colors.transparent),
        ),
        child: Text(label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: selected ? const Color(0xFFA34D37) : Colors.grey[700],
            )),
      ),
    );
  }
}

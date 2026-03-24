import 'package:flutter/material.dart';
import '../models/restaurant_model.dart';
import '../services/supabase_service.dart';
import 'restaurant_detail_screen.dart';
import 'filter_bottom_sheet.dart';
import 'user/notifications_screen.dart';
import 'user/profile_screen.dart';

// ═══════════════════════════════════════════════════════
//  DISCOVER SCREEN – Agoda-style for Quy Nhon restaurants
// ═══════════════════════════════════════════════════════
class DiscoverScreen extends StatefulWidget {
  @override
  _DiscoverScreenState createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _api = apiService;
  final TextEditingController _searchController = TextEditingController();
  late Future<List<RestaurantModel>> _future;
  Map<String, dynamic> _activeFilters = {
    'tags': <String>[],
  };
  Set<String> _favoriteIds = {};

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Hải Sản',    'icon': Icons.set_meal},
    {'label': 'Đặc Sản',   'icon': Icons.local_dining},
    {'label': 'Bar/Pub',   'icon': Icons.local_bar},
    {'label': 'Sang Trọng','icon': Icons.workspace_premium},
    {'label': 'Bình Dân',  'icon': Icons.rice_bowl},
    {'label': 'Ăn Sáng',   'icon': Icons.breakfast_dining},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = _api.getRestaurants(
        query: _searchController.text,
        filters: _activeFilters,
      );
    });
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final favs = await _api.getFavorites();
    if (mounted) setState(() => _favoriteIds = favs.toSet());
  }

  Future<void> _toggleFavorite(RestaurantModel r) async {
    if (!apiService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để lưu yêu thích'), backgroundColor: Colors.orange),
      );
      return;
    }
    await _api.toggleFavorite(r.id);
    _loadFavorites();
  }

  void _openFilter() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(activeFilters: _activeFilters),
    );
    if (result != null) {
      setState(() => _activeFilters = result);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildCategoryRow(),
            _buildPromoHeader(),
            Expanded(child: _buildRestaurantList()),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      color: const Color(0xFFA34D37),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.location_on, color: Colors.white70, size: 14),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text('TP. Quy Nhơn, Bình Định',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                const Text('Khám phá ẩm thực',
                    style: TextStyle(color: Colors.white, fontSize: 20,
                        fontWeight: FontWeight.bold),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                ),
                child: Stack(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      radius: 20,
                      child: const Icon(Icons.notifications_none,
                          color: Colors.white, size: 22),
                    ),
                    Positioned(
                      right: 2, top: 2,
                      child: Container(
                        width: 9, height: 9,
                        decoration: BoxDecoration(
                            color: Colors.yellow, shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFA34D37), width: 1.5)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  radius: 20,
                  child: const Icon(Icons.person_outline, color: Colors.white, size: 22),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // ─── Search bar ───────────────────────────────────────
  Widget _buildSearchBar() {
    return Transform.translate(
      offset: const Offset(0, -1),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
              blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Icon(Icons.search, color: Color(0xFFA34D37), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _load(),
                onChanged: (_) {
                  // Đơn giản hóa, tìm kiếm ngay khi gõ (có thể thêm debounce timer)
                  _load();
                },
                decoration: InputDecoration(
                  hintText: 'Tìm nhà hàng, món ăn, khu vực...',
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  border: InputBorder.none,
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _load();
                          },
                        )
                      : null,
                ),
              ),
            ),
            GestureDetector(
              onTap: _openFilter,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFA34D37),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tune, color: Colors.white, size: 16),
                    if ((_activeFilters['tags'] as List).isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text('${(_activeFilters['tags'] as List).length}',
                            style: const TextStyle(color: Color(0xFFA34D37),
                                fontWeight: FontWeight.bold, fontSize: 11)),
                      )
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Categories ───────────────────────────────────────
  Widget _buildCategoryRow() {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final categoryItem = _categories[i];
          final tags = _activeFilters['tags'] as List<String>? ?? [];
          final selected = tags.contains(categoryItem['label']);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (selected) {
                  tags.remove(categoryItem['label']);
                } else {
                  tags.add(categoryItem['label'] as String);
                }
                _activeFilters['tags'] = tags;
              });
              _load();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFA34D37) : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
                        blurRadius: 10, offset: const Offset(0, 2))],
                  ),
                  child: Icon(categoryItem['icon'] as IconData,
                      color: selected ? Colors.white : const Color(0xFFA34D37),
                      size: 24),
                ),
                const SizedBox(height: 6),
                Text(categoryItem['label'] as String,
                    style: TextStyle(fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: selected ? const Color(0xFFA34D37) : Colors.grey[700])),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Section header ───────────────────────────────────
  Widget _buildPromoHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            (_activeFilters['tags'] as List).isEmpty && _searchController.text.isEmpty
                ? 'Gợi ý hôm nay 🔥'
                : 'Kết quả tìm kiếm',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: () { 
              _searchController.clear(); 
              setState(() => _activeFilters = {'tags': <String>[]}); 
              _load(); 
            },
            child: const Text('Xem tất cả',
                style: TextStyle(color: Color(0xFFA34D37),
                    fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // ─── Restaurant list ──────────────────────────────────
  Widget _buildRestaurantList() {
    return FutureBuilder<List<RestaurantModel>>(
      future: _future,
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFA34D37)));
        }
        if (snap.hasError || !snap.hasData || snap.data!.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 12),
                const Text('Không tìm thấy nhà hàng nào',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        final list = snap.data!;
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          itemCount: list.length,
          itemBuilder: (_, i) => _RestaurantCard(
            restaurant: list[i],
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => RestaurantDetailScreen(restaurantId: list[i].id),
            )),
            isFavorite: _favoriteIds.contains(list[i].id),
            onFavoriteToggle: () => _toggleFavorite(list[i]),
          ),
        );
      },
    );
  }
}

// ═══════════════════════════════════════════════════════
//  Restaurant Card – Agoda-like card
// ═══════════════════════════════════════════════════════
class _RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  const _RestaurantCard({
    required this.restaurant,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Photo ──────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    r.thumbnails[0],
                    height: 185, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        height: 185, color: Colors.grey[200],
                        child: const Icon(Icons.restaurant, size: 60, color: Colors.grey)),
                  ),
                ),
                // Rating badge
                Positioned(
                  top: 12, left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.orange, size: 14),
                        const SizedBox(width: 3),
                        Text(r.rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text(' (${r.reviewCount})',
                            style: const TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                  ),
                ),
                // Promo badge
                if (r.isPromoted && r.promoLabel != null)
                  Positioned(
                    top: 12, right: 50,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFA34D37),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(r.promoLabel!,
                          style: const TextStyle(color: Colors.white,
                              fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ),
                // Bookmark
                Positioned(
                  top: 8, right: 12,
                  child: GestureDetector(
                    onTap: onFavoriteToggle,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.88),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFavorite ? Icons.bookmark : Icons.bookmark_border,
                        color: const Color(0xFFA34D37), size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Info ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(r.name,
                            style: const TextStyle(fontSize: 16,
                                fontWeight: FontWeight.bold),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 8),
                      Text(r.priceRange,
                          style: const TextStyle(color: Color(0xFFA34D37),
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 13, color: Colors.grey),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(r.address,
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Text('${r.distance} km',
                          style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Category tags
                  Wrap(
                    spacing: 6,
                    children: r.category.map((c) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECE9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(c,
                          style: const TextStyle(color: Color(0xFFA34D37),
                              fontSize: 11, fontWeight: FontWeight.w600)),
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.access_time_filled,
                                size: 13, color: Colors.green),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(r.openHours,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.green,
                                      fontSize: 12, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: onTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA34D37),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          elevation: 0,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Đặt bàn',
                            style: TextStyle(color: Colors.white,
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/restaurant_model.dart';
import '../services/supabase_service.dart';
import 'menu_screen.dart';
import 'booking_screen.dart';
import 'gallery_screen.dart';
import 'amenities_screen.dart';
import '../widgets/review_section.dart';

// ═══════════════════════════════════════════════════════
//  RESTAURANT DETAIL SCREEN – Agoda-style
// ═══════════════════════════════════════════════════════
class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantId;
  const RestaurantDetailScreen({Key? key, required this.restaurantId}) : super(key: key);
  @override
  _RestaurantDetailScreenState createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  final _api = apiService;
  late Future<RestaurantModel> _future;
  bool _isFavorited = false;
  int _currentPhotoIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _future = _api.getRestaurantDetails(widget.restaurantId);
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final favorites = await apiService.getFavorites();
    if (mounted) {
      setState(() {
        _isFavorited = favorites.contains(widget.restaurantId);
      });
    }
  }

  Future<void> _openInMaps(String address, String restaurantName) async {
    // Thử mở Google Maps app trước
    final encodedName = Uri.encodeComponent(restaurantName);
    final encodedAddress = Uri.encodeComponent(address);

    // Thử Google Maps app scheme
    final gmmUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encodedName+$encodedAddress',
    );

    try {
      if (await canLaunchUrl(gmmUri)) {
        await launchUrl(gmmUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: mở trình duyệt
        await launchUrl(gmmUri, mode: LaunchMode.inAppWebView);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể mở bản đồ. Hãy kiểm tra lại địa chỉ.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<RestaurantModel>(
      future: _future,
      builder: (ctx, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Color(0xFFA34D37))),
          );
        }
        if (snap.hasError || !snap.hasData) {
          return const Scaffold(body: Center(child: Text('Lỗi tải dữ liệu.')));
        }
        final r = snap.data!;
        return Scaffold(
          backgroundColor: Colors.white,
          body: CustomScrollView(
            slivers: [
              _buildSliverAppBar(r),
              SliverToBoxAdapter(child: _buildBody(r, context)),
            ],
          ),
          bottomNavigationBar: _buildBottomBar(r, context),
        );
      },
    );
  }

  // ─── Photo slider app bar ─────────────────────────────
  Widget _buildSliverAppBar(RestaurantModel r) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: const Color(0xFFA34D37),
      leading: CircleAvatar(
        backgroundColor: Colors.black38,
        child: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: Icon(
              _isFavorited ? Icons.favorite : Icons.favorite_border,
              color: _isFavorited ? Colors.red : Colors.white,
              size: 20,
            ),
            onPressed: () async {
              final newValue = await apiService.toggleFavorite(widget.restaurantId);
              setState(() => _isFavorited = newValue);
            },
          ),
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          backgroundColor: Colors.black38,
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.white, size: 20),
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 12),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: r.thumbnails.length,
              onPageChanged: (i) => setState(() => _currentPhotoIndex = i),
              itemBuilder: (_, i) => Image.network(
                r.thumbnails[i],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.grey[200]),
              ),
            ),
            // Photo indicator dots
            Positioned(
              bottom: 16, left: 0, right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(r.thumbnails.length, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _currentPhotoIndex ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _currentPhotoIndex ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                )),
              ),
            ),
            // Photo count badge
            Positioned(
              bottom: 12, right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.photo_library, color: Colors.white, size: 13),
                    const SizedBox(width: 4),
                    Text('${r.thumbnails.length} ảnh',
                        style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Body ─────────────────────────────────────────────
  Widget _buildBody(RestaurantModel r, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + rating
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(r.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECE9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                    const SizedBox(width: 4),
                    Text(r.rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold,
                            color: Colors.orange, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${r.reviewCount} đánh giá',
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 12),

          // Tags
          Wrap(
            spacing: 8, runSpacing: 6,
            children: r.tags.map((t) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECE9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(t, style: const TextStyle(
                  color: Color(0xFFA34D37), fontSize: 12, fontWeight: FontWeight.w600)),
            )).toList(),
          ),
          const SizedBox(height: 16),

          // Info pills row
          Row(
            children: [
              _infoPill(Icons.access_time_filled, r.openHours, Colors.green),
              const SizedBox(width: 8),
              _infoPill(Icons.attach_money, r.priceRange, const Color(0xFFA34D37)),
              const SizedBox(width: 8),
              _infoPill(Icons.location_on_outlined, '${r.distance} km', Colors.blue),
            ],
          ),
          const SizedBox(height: 16),

          // Phone
          Row(
            children: [
              const Icon(Icons.phone_outlined, color: Color(0xFFA34D37), size: 16),
              const SizedBox(width: 8),
              Text(r.phone.isNotEmpty ? r.phone : 'Chưa cập nhật',
                  style: const TextStyle(color: Color(0xFFA34D37),
                      fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 20),

          // Description
          const Text('Giới thiệu',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(r.description,
              style: TextStyle(color: Colors.grey[700], height: 1.6, fontSize: 13)),
          const SizedBox(height: 20),

          // Quick action buttons (Agoda-style)
          const Text('Khám phá thêm',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _quickAction(Icons.photo_library_outlined, 'Thư viện ảnh', () =>
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => GalleryScreen(
                          restaurantName: r.name, images: r.thumbnails)))),
              _quickAction(Icons.restaurant_menu_outlined, 'Thực đơn', () =>
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => MenuScreen(
                          restaurantId: r.id,
                          restaurantName: r.name,
                          restaurantAddress: r.address,
                          restaurantImage: r.coverImage,)))),
              _quickAction(Icons.wifi_outlined, 'Tiện ích', () =>
                  Navigator.push(context, MaterialPageRoute(
                      builder: (_) => AmenitiesScreen(
                          restaurantName: r.name, amenities: r.amenities)))),
              _quickAction(Icons.map_outlined, 'Bản đồ', () {}),
            ],
          ),
          const SizedBox(height: 24),

          // Table type selector
          const Text('Chọn loại bàn',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildTableGrid(r, context),
          const SizedBox(height: 24),

          // Amenities preview
          const Text('Tiện ích nổi bật',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: r.amenities.map((a) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFFA34D37), size: 14),
                  const SizedBox(width: 6),
                  Text(a,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),

          // Address
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Địa chỉ',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () {},
                child: const Text('Xem bản đồ',
                    style: TextStyle(color: Color(0xFFA34D37),
                        fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () => _openInMaps(r.address, r.name),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F6FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Color(0xFFA34D37), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      r.address,
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openInMaps(r.address, r.name),
              icon: const Icon(Icons.directions, size: 18),
              label: const Text('Chỉ đường'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFA34D37),
                side: const BorderSide(color: Color(0xFFA34D37)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // Reviews
          ReviewSection(restaurantId: r.id),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _infoPill(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 5),
          Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFDECE9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: const Color(0xFFA34D37), size: 26),
          ),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildTableGrid(RestaurantModel r, BuildContext context) {
    final tables = [
      {'name': 'Bàn 2 người', 'icon': Icons.person_outline, 'note': 'Còn 5 bàn'},
      {'name': 'Bàn 4 người', 'icon': Icons.people_outline, 'note': 'Còn 2 bàn'},
      {'name': 'Bàn 6 người', 'icon': Icons.groups_outlined, 'note': 'Còn 1 bàn'},
      {'name': 'Phòng VIP',   'icon': Icons.workspace_premium, 'note': 'Liên hệ'},
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: tables.map((t) => GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => BookingScreen(
              restaurantId: r.id,
              restaurantName: r.name,
              restaurantAddress: r.address,
              restaurantImage: r.coverImage,
            ))),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F6FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(t['icon'] as IconData, color: const Color(0xFFA34D37), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t['name'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Text(t['note'] as String,
                        style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  // ─── Bottom bar ───────────────────────────────────────
  Widget _buildBottomBar(RestaurantModel r, BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
              blurRadius: 12, offset: const Offset(0, -4))],
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            // Phone CTA
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFA34D37)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.phone, color: Color(0xFFA34D37), size: 22),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => BookingScreen(
                      restaurantId: r.id,
                      restaurantName: r.name,
                      restaurantAddress: r.address,
                      restaurantImage: r.coverImage,
                    ))),
                icon: const Icon(Icons.calendar_month, color: Colors.white, size: 18),
                label: const Text('Đặt bàn ngay',
                    style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA34D37),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import '../../models/booking_model.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  RealtimeChannel? _channel;
  String? _restaurantId;
  Map<String, dynamic>? _restaurant;
  List<BookingModel> _bookings = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() { _loading = true; _error = null; });
    try {
      // 1. Lấy restaurant_id từ profile owner
      final rid = await apiService.getOwnerRestaurantId();
      if (rid == null) {
        setState(() { _error = 'Tài khoản của bạn chưa được liên kết với nhà hàng.\nLiên hệ admin để thiết lập.'; _loading = false; });
        return;
      }
      _restaurantId = rid;

      // 2. Load restaurant info + bookings song song
      final results = await Future.wait([
        apiService.getRestaurantById(rid),
        apiService.getOwnerBookings(rid),
      ]);

      if (mounted) {
        setState(() {
          _restaurant = results[0] as Map<String, dynamic>?;
          _bookings = results[1] as List<BookingModel>;
          _loading = false;
        });
      }

      // 3. Setup realtime SAU khi có restaurantId
      _setupRealtime(rid);
    } catch (e) {
      if (mounted) setState(() { _error = 'Lỗi tải dữ liệu: $e'; _loading = false; });
    }
  }

  void _setupRealtime(String rid) {
    _channel = Supabase.instance.client
        .channel('dashboard_bookings_$rid')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'bookings',
          callback: (payload) async {
            if (mounted && _restaurantId != null) {
              final bookings = await apiService.getOwnerBookings(_restaurantId!);
              if (mounted) setState(() { _bookings = bookings; });
            }
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    if (_channel != null) Supabase.instance.client.removeChannel(_channel!);
    super.dispose();
  }

  // ─── Stats helpers ────────────────────────────────────────
  int get _totalBookings => _bookings.length;
  int get _pendingCount => _bookings.where((b) => b.status == 'pending').length;
  int get _confirmedCount => _bookings.where((b) => b.status == 'confirmed').length;
  int get _todayCount {
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';
    return _bookings.where((b) => b.date.contains(todayStr) || b.date == todayStr).length;
  }
  List<BookingModel> get _recentPending => _bookings.where((b) => b.status == 'pending').take(5).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _loading
          ? _buildLoading()
          : _error != null
              ? _buildError()
              : _buildDashboard(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Color(0xFFD32F2F)),
          SizedBox(height: 16),
          Text('Đang tải dữ liệu nhà hàng...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.store_mall_directory_outlined, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Đã xảy ra lỗi',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 15),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _init,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    final restaurantName = _restaurant?['name'] ?? 'Nhà hàng của bạn';
    final thumbnails = (_restaurant?['thumbnails'] as List?)?.cast<String>() ?? [];
    final coverImg = thumbnails.isNotEmpty ? thumbnails[0] : null;
    final ownerName = apiService.currentUser?.email?.split('@')[0] ?? 'Owner';

    return CustomScrollView(
      slivers: [
        // ─── App Bar với cover ───────────────────────────────
        SliverAppBar(
          expandedHeight: 180,
          floating: false,
          pinned: true,
          backgroundColor: const Color(0xFFD32F2F),
          automaticallyImplyLeading: false,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(restaurantName,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text('Xin chào, $ownerName 👋',
                    style: TextStyle(fontSize: 10, color: Colors.white.withAlpha(200))),
              ],
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (coverImg != null)
                  Image.network(
                    coverImg,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: const Color(0xFFB71C1C)),
                  )
                else
                  Container(color: const Color(0xFFB71C1C)),
                // gradient overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.transparent, Colors.black.withAlpha(160)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _init,
            ),
          ],
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── 4 Stats Cards ───────────────────────────
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  childAspectRatio: 1.7,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _statCard('Tổng đặt bàn', '$_totalBookings', Icons.calendar_today, const Color(0xFFD32F2F), const Color(0xFFFDECE9)),
                    _statCard('Hôm nay', '$_todayCount', Icons.today, Colors.blue, const Color(0xFFE3F2FD)),
                    _statCard('Đã xác nhận', '$_confirmedCount', Icons.check_circle, Colors.green, const Color(0xFFE8F5E9)),
                    _statCard('Chờ xử lý', '$_pendingCount', Icons.hourglass_top, Colors.orange, const Color(0xFFFFF8E1),
                        hasBadge: _pendingCount > 0),
                  ],
                ),

                const SizedBox(height: 24),

                // ─── Yêu cầu đặt bàn mới nhất ───────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Text('Yêu cầu đặt bàn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        if (_pendingCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFFD32F2F), shape: BoxShape.circle),
                            child: Text('$_pendingCount', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ],
                    ),
                    if (_pendingCount > 0)
                      Text('${_pendingCount} chờ xử lý', style: TextStyle(color: Colors.orange[700], fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),

                const SizedBox(height: 12),

                if (_recentPending.isEmpty)
                  _buildEmptyState()
                else
                  ...(_recentPending.map((b) => _buildPendingCard(b))),

                // ─── Tất cả booking gần đây ─────────────────
                if (_bookings.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('Toàn bộ đặt bàn gần đây', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  ...(_bookings.take(10).map((b) => _buildBookingRow(b))),
                ],

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, Color bg, {bool hasBadge = false}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
                  Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
          if (hasBadge)
            Positioned(
              top: 0, right: 0,
              child: Container(
                width: 10, height: 10,
                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 48, color: Color(0xFFE0E0E0)),
          SizedBox(height: 8),
          Text('Chưa có yêu cầu đặt bàn nào', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildPendingCard(BookingModel b) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: const Border(left: BorderSide(color: Color(0xFFD32F2F), width: 4)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(8), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: const Color(0xFFFDECE9), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.person, color: Color(0xFFD32F2F), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bàn ${b.tableType}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    Text('${b.date} • ${b.timeSlot} • ${b.guestCount} người',
                        style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.orange.withAlpha(25), borderRadius: BorderRadius.circular(20)),
                child: const Text('CHỜ', style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          if (b.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: Colors.amber.withAlpha(20), borderRadius: BorderRadius.circular(6)),
              child: Text('📝 ${b.note}', style: const TextStyle(fontSize: 12, color: Colors.black87)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    if (b.id == null) return;
                    await apiService.updateBookingStatus(b.id!, 'cancelled');
                    _init();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    side: BorderSide(color: Colors.grey[300]!),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Từ chối', style: TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (b.id == null) return;
                    await apiService.updateBookingStatus(b.id!, 'confirmed');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('✅ Đã xác nhận đặt bàn!'), backgroundColor: Colors.green),
                      );
                      _init();
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Xác nhận', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD32F2F),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingRow(BookingModel b) {
    final Color statusColor;
    final String statusLabel;
    switch (b.status) {
      case 'confirmed': statusColor = Colors.green; statusLabel = 'Đã xác nhận'; break;
      case 'cancelled': statusColor = Colors.red; statusLabel = 'Đã hủy'; break;
      case 'completed': statusColor = Colors.blue; statusLabel = 'Hoàn thành'; break;
      default: statusColor = Colors.orange; statusLabel = 'Chờ duyệt';
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          Icon(Icons.table_restaurant_outlined, color: Colors.grey[400], size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bàn ${b.tableType} • ${b.guestCount} người', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text('${b.date} | ${b.timeSlot}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withAlpha(25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

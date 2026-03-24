import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/booking_model.dart';
import '../../services/supabase_service.dart';

class ManageBookingsScreen extends StatefulWidget {
  const ManageBookingsScreen({super.key});

  @override
  State<ManageBookingsScreen> createState() => _ManageBookingsScreenState();
}

class _ManageBookingsScreenState extends State<ManageBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  RealtimeChannel? _channel;
  String? _restaurantId;
  bool _initLoading = true;
  String? _initError;
  List<BookingModel> _bookings = [];
  bool _bookingsLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _init();
  }

  Future<void> _init() async {
    setState(() { _initLoading = true; _initError = null; });
    final rid = await apiService.getOwnerRestaurantId();
    if (!mounted) return;
    if (rid == null) {
      setState(() { _initError = 'Tài khoản chưa được liên kết với nhà hàng.'; _initLoading = false; });
      return;
    }
    _restaurantId = rid;
    setState(() { _initLoading = false; });
    await _loadBookings();
    _setupRealtime(rid);
  }

  void _setupRealtime(String rid) {
    _channel = Supabase.instance.client
        .channel('manage_bookings_$rid')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'bookings',
          callback: (payload) {
            if (mounted) _loadBookings();
          },
        )
        .subscribe();
  }

  Future<void> _loadBookings() async {
    if (_restaurantId == null) return;
    setState(() { _bookingsLoading = true; });
    final list = await apiService.getOwnerBookings(_restaurantId!);
    if (mounted) setState(() { _bookings = list; _bookingsLoading = false; });
  }

  @override
  void dispose() {
    if (_channel != null) {
      Supabase.instance.client.removeChannel(_channel!);
    }
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String bookingId, String status) async {
    final ok = await apiService.updateBookingStatus(bookingId, status);
    if (mounted) {
      final label = status == 'confirmed' ? '✅ Đã xác nhận đặt bàn' : status == 'cancelled' ? '❌ Đã từ chối' : '✔️ Đã cập nhật';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(label),
        backgroundColor: status == 'confirmed' ? Colors.green : Colors.red,
      ));
      if (ok) _loadBookings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'LỊCH ĐẶT BÀN',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF9F9F9),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFD32F2F)),
            onPressed: _loadBookings,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFD32F2F),
          labelColor: const Color(0xFFD32F2F),
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Chờ duyệt'),
            Tab(text: 'Đã xác nhận'),
            Tab(text: 'Lịch sử'),
          ],
        ),
      ),
      body: _initLoading
          ? const Center(child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFFD32F2F)),
                SizedBox(height: 12),
                Text('Đang tải dữ liệu...', style: TextStyle(color: Colors.grey)),
              ],
            ))
          : _initError != null
              ? Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.store_mall_directory_outlined, size: 60, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(_initError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _init, child: const Text('Thử lại'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white)),
                  ],
                ))
              : _bookingsLoading && _bookings.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildBookingList(_bookings.where((b) => b.status == 'pending').toList(), showActions: true),
                        _buildBookingList(_bookings.where((b) => b.status == 'confirmed').toList(), showActions: false, confirmedView: true),
                        _buildBookingList(_bookings.where((b) => b.status == 'cancelled' || b.status == 'completed').toList(), showActions: false, isHistory: true),
                      ],
                    ),
    );
  }

  Widget _buildBookingList(
    List<BookingModel> bookings, {
    required bool showActions,
    bool confirmedView = false,
    bool isHistory = false,
  }) {
    if (bookings.isEmpty) {
      final icon = isHistory ? Icons.history : confirmedView ? Icons.check_circle_outline : Icons.hourglass_empty;
      final msg = isHistory ? 'Không có lịch sử' : confirmedView ? 'Chưa có đơn nào được xác nhận' : 'Không có đơn chờ duyệt';
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(msg, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => _loadBookings(),
      color: const Color(0xFFD32F2F),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length,
        itemBuilder: (_, i) {
          final b = bookings[i];
          return _BookingRequestCard(
            booking: b,
            showActions: showActions,
            confirmedView: confirmedView,
            isHistory: isHistory,
            onConfirm: () async {
              if (b.id != null) await _updateStatus(b.id!, 'confirmed');
            },
            onCancel: () async {
              if (b.id != null) await _updateStatus(b.id!, 'cancelled');
            },
            onComplete: () async {
              if (b.id != null) await _updateStatus(b.id!, 'completed');
            },
          );
        },
      ),
    );
  }
}

// ─── Booking Card ─────────────────────────────────
class _BookingRequestCard extends StatelessWidget {
  final BookingModel booking;
  final bool showActions;
  final bool confirmedView;
  final bool isHistory;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final VoidCallback onComplete;

  const _BookingRequestCard({
    required this.booking,
    required this.showActions,
    required this.confirmedView,
    required this.isHistory,
    required this.onConfirm,
    required this.onCancel,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(booking.status);
    final statusLabel = booking.statusLabel;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: showActions ? const Color(0xFFD32F2F).withOpacity(0.3) : Colors.grey[200]!,
          width: showActions ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          // Header strip
          if (showActions)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD32F2F).withOpacity(0.06),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(color: Color(0xFFD32F2F), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  const Text('CHỜ XÁC NHẬN', style: TextStyle(color: Color(0xFFD32F2F), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  const Spacer(),
                  Text(booking.createdAt != null ? _formatDate(booking.createdAt!) : '', style: const TextStyle(color: Colors.grey, fontSize: 10)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Avatar icon
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDECE9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person, color: Color(0xFFD32F2F)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bàn ${booking.tableType}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Tạo: ${booking.createdAt != null ? _formatDate(booking.createdAt!) : "---"}',
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    if (!showActions)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(statusLabel, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                // Info pills
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _infoBadge(Icons.calendar_today_outlined, booking.date),
                    _infoBadge(Icons.access_time, booking.timeSlot),
                    _infoBadge(Icons.people_outline, '${booking.guestCount} người'),
                    _infoBadge(Icons.table_restaurant_outlined, booking.tableType),
                  ],
                ),
                if (booking.note.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.note_outlined, size: 14, color: Colors.amber),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            booking.note,
                            style: TextStyle(fontSize: 12, color: Colors.grey[700], fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (showActions) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.close, size: 16),
                          label: const Text('Từ chối'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey[700],
                            side: BorderSide(color: Colors.grey[300]!),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: onConfirm,
                          icon: const Icon(Icons.check_circle_outline, size: 16),
                          label: const Text('Xác nhận đặt bàn'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (confirmedView) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onComplete,
                      icon: const Icon(Icons.done_all, size: 16),
                      label: const Text('Đánh dấu hoàn thành'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 11, color: Colors.black87)),
        ],
      ),
    );
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')} ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
    } catch (_) {
      return isoDate;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed': return Colors.green;
      case 'cancelled': return Colors.red;
      case 'completed': return Colors.blue;
      default: return Colors.orange;
    }
  }
}

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'my_bookings_screen.dart';

class BookingSuccessScreen extends StatefulWidget {
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantImage;
  final String date;
  final String time;
  final int guestCount;
  final String bookingId;

  const BookingSuccessScreen({
    super.key,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantImage,
    required this.date,
    required this.time,
    required this.guestCount,
    required this.bookingId,
  });

  @override
  State<BookingSuccessScreen> createState() => _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends State<BookingSuccessScreen> {
  String _formatDate(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return dateStr;
      final months = ['Th1','Th2','Th3','Th4','Th5','Th6','Th7','Th8','Th9','Th10','Th11','Th12'];
      final day = int.parse(parts[2]);
      final monthIdx = int.parse(parts[1]) - 1;
      return '$day ${months[monthIdx]}';
    } catch (_) {
      return dateStr;
    }
  }

  String _formatDateFull(String dateStr) {
    try {
      final parts = dateStr.split('-');
      if (parts.length != 3) return dateStr;
      final weekdays = ['Chủ Nhật','Thứ Hai','Thứ Ba','Thứ Tư','Thứ Năm','Thứ Sáu','Thứ Bảy'];
      final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final weekday = weekdays[dt.weekday % 7];
      return '$weekday, ${_formatDate(dateStr)}';
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Xác nhận Đặt bàn',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDECE9),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xFFA34D37),
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Đặt bàn thành công!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bàn của bạn đã được giữ chỗ. Chúng tôi\nđã gửi email xác nhận cho bạn.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              // Card Details
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5D5D1), width: 1.5),
                  color: const Color(0xFFFDFBFB),
                ),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundImage: NetworkImage(widget.restaurantImage),
                      backgroundColor: Colors.grey[200],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.restaurantName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.restaurantAddress,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final encodedAddr = Uri.encodeComponent(widget.restaurantAddress);
                        final uri = Uri.parse(
                          'https://www.google.com/maps/search/?api=1&query=$encodedAddr',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.map_outlined, size: 14, color: Color(0xFFA34D37)),
                          SizedBox(width: 4),
                          Text(
                            'Xem bản đồ',
                            style: TextStyle(
                              color: Color(0xFFA34D37),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildInfoRow(Icons.restaurant, 'TÊN NHÀ HÀNG', widget.restaurantName),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.calendar_today, 'NGÀY', _formatDateFull(widget.date)),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.access_time, 'GIỜ', widget.time),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.people_outline, 'SỐ KHÁCH', '${widget.guestCount} Khách'),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
                      (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFA34D37),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Xem đơn đặt của tôi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text(
                  'Quay lại Trang chủ',
                  style: TextStyle(
                    color: Color(0xFFA34D37),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECE9),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFA34D37), size: 18),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        )
      ],
    );
  }
}

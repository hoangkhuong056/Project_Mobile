import 'package:flutter/material.dart';
import 'user/booking_success_screen.dart';
import '../models/booking_model.dart';
import '../services/supabase_service.dart';

class BookingScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantImage;

  const BookingScreen({
    Key? key,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantImage,
  }) : super(key: key);

  @override
  _BookingScreenState createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int selectedDateIndex = 0;
  int selectedTimeIndex = 1;
  int selectedTableIndex = 0;
  int guestCount = 4;
  bool _isLoading = false;
  final TextEditingController _noteController = TextEditingController();

  // Tạo danh sách ngày 5 ngày tới
  late final List<DateTime> _dateTimes;
  late final List<String> dates;
  late final List<String> weekdays;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateTimes = List.generate(5, (i) => now.add(Duration(days: i)));
    dates = _dateTimes.map((d) => d.day.toString().padLeft(2, '0')).toList();
    weekdays = _dateTimes.map((d) {
      const days = ['CN','T2','T3','T4','T5','T6','T7'];
      return days[d.weekday % 7];
    }).toList();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }
  final List<String> times = ['18:00', '18:30', '19:00', '19:30', '20:00', '20:30'];
  final List<Map<String, dynamic>> tables = [
    {'name': 'Bàn tiêu chuẩn', 'icon': Icons.table_restaurant},
    {'name': 'View biển', 'icon': Icons.water},
    {'name': 'Ngoài trời', 'icon': Icons.deck},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Lên lịch Đặt bàn và Chọn loại bàn', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Chọn ngày', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: List.generate(dates.length, (index) {
                  bool isActive = index == selectedDateIndex;
                  return GestureDetector(
                    onTap: () => setState(() => selectedDateIndex = index),
                    child: Container(
                      width: 65,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFFA34D37) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isActive ? const Color(0xFFA34D37) : Colors.grey[200]!),
                        boxShadow: isActive ? [BoxShadow(color: const Color(0xFFA34D37).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                      ),
                      child: Column(
                        children: [
                          Text(weekdays[index], style: TextStyle(color: isActive ? Colors.white70 : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(dates[index], style: TextStyle(color: isActive ? Colors.white : Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(weekdays[(selectedDateIndex + index) % 7], style: TextStyle(color: isActive ? Colors.white70 : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 32),

            const Text('Chọn khung giờ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12, runSpacing: 12,
              children: List.generate(times.length, (index) {
                bool isActive = index == selectedTimeIndex;
                return GestureDetector(
                  onTap: () => setState(() => selectedTimeIndex = index),
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 48 - 24) / 3, // 3 cols, 24 padding horizontal, 12 spacing left
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: isActive ? const Color(0xFFA34D37) : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: isActive ? const Color(0xFFA34D37) : Colors.grey[200]!),
                      boxShadow: isActive ? [BoxShadow(color: const Color(0xFFA34D37).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                    ),
                    child: Text(times[index], style: TextStyle(color: isActive ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),

            const Text('Chọn loại bàn', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: List.generate(tables.length, (index) {
                  bool isActive = index == selectedTableIndex;
                  return GestureDetector(
                    onTap: () => setState(() => selectedTableIndex = index),
                    child: Container(
                      width: 110,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFFA34D37) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isActive ? const Color(0xFFA34D37) : Colors.grey[200]!),
                        boxShadow: isActive ? [BoxShadow(color: const Color(0xFFA34D37).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                      ),
                      child: Column(
                        children: [
                          Icon(tables[index]['icon'], color: isActive ? Colors.white : Colors.grey, size: 32),
                          const SizedBox(height: 12),
                          Text(tables[index]['name'], style: TextStyle(color: isActive ? Colors.white : Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 32),

            const Text('Số lượng khách', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[200]!),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () { if(guestCount>1) setState(()=>guestCount--); },
                    child: CircleAvatar(backgroundColor: const Color(0xFFF5E4E0), radius: 24, child: const Icon(Icons.remove, color: Color(0xFFA34D37))),
                  ),
                  Column(
                    children: [
                      Text('$guestCount', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      const Text('KHÁCH', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => setState(()=>guestCount++),
                    child: CircleAvatar(backgroundColor: const Color(0xFFA34D37), radius: 24, child: const Icon(Icons.add, color: Colors.white)),
                  )
                ],
              ),
            ),
            const SizedBox(height: 32),

            const Text('Ghi chú thêm', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'VD: Tiệc sinh nhật, bàn cạnh cửa sổ, dị ứng thực phẩm...',
                hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey[200]!)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey[200]!)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFA34D37))),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: ElevatedButton(
            onPressed: _isLoading ? null : () async {
              // Kiểm tra đăng nhập
              if (!apiService.isLoggedIn) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Vui lòng đăng nhập để đặt bàn'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              setState(() => _isLoading = true);

              final selectedDate = _dateTimes[selectedDateIndex];
              final dateStr = '${selectedDate.year}-${selectedDate.month.toString().padLeft(2,'0')}-${selectedDate.day.toString().padLeft(2,'0')}';

              final booking = BookingModel(
                restaurantId: widget.restaurantId,
                date: dateStr,
                timeSlot: times[selectedTimeIndex],
                tableType: tables[selectedTableIndex]['name'] as String,
                guestCount: guestCount,
                note: _noteController.text.trim(),
              );

              final success = await apiService.createBooking(booking);
              if (mounted) setState(() => _isLoading = false);

              if (success && mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (_) => BookingSuccessScreen(
                    restaurantName: widget.restaurantName,
                    restaurantAddress: widget.restaurantAddress,
                    restaurantImage: widget.restaurantImage,
                    date: dateStr,
                    time: times[selectedTimeIndex],
                    guestCount: guestCount,
                    bookingId: widget.restaurantId,
                  ),
                ));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Không thể đặt bàn. Vui lòng thử lại.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFA34D37),
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 4,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Text('Xác nhận đặt bàn', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';

class AmenitiesScreen extends StatelessWidget {
  final String restaurantName;
  final List<String> amenities;

  const AmenitiesScreen({Key? key, required this.restaurantName, required this.amenities}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Tiện ích nhà hàng', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(restaurantName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Danh sách các dịch vụ & tiện ích có sẵn', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: amenities.length,
              itemBuilder: (context, index) {
                final amenity = amenities[index];
                IconData icon;
                String subtitle;
                if(amenity.contains('Wifi')) { icon = Icons.wifi; subtitle = 'Tốc độ cao, phủ sóng toàn bộ nhà hàng'; }
                else if(amenity.contains('xe')) { icon = Icons.directions_car; subtitle = 'Bãi đỗ rộng rãi, có nhân viên bảo vệ'; }
                else if(amenity.contains('hút thuốc')) { icon = Icons.smoking_rooms; subtitle = 'Không gian ngoài trời thoáng mát'; }
                else if(amenity.contains('Máy lạnh')) { icon = Icons.ac_unit; subtitle = 'Luôn duy trì nhiệt độ dễ chịu 24°C'; }
                else if(amenity.contains('thẻ')) { icon = Icons.credit_card; subtitle = 'Chấp nhận Visa, Mastercard, JCB'; }
                else { icon = Icons.child_care; subtitle = 'An toàn và sạch sẽ cho bé yêu'; }

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey[100]!)),
                  child: Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: const BoxDecoration(color: Color(0xFFF5E4E0), shape: BoxShape.circle),
                        child: Icon(icon, color: const Color(0xFFA34D37)),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(amenity, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(color: Colors.white, child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.calendar_today, color: Colors.white, size: 18),
                label: const Text('Đặt bàn ngay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA34D37),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          )),
          const SharedBottomNav(currentIndex: 0),
        ],
      ),
    );
  }
}

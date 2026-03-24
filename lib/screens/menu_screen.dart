import 'package:flutter/material.dart';
import '../models/menu_model.dart';
import '../services/supabase_service.dart';
import 'booking_screen.dart';

class MenuScreen extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  final String restaurantAddress;
  final String restaurantImage;

  const MenuScreen({
    Key? key,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantAddress,
    required this.restaurantImage,
  }) : super(key: key);

  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _apiService = apiService;
  late Future<List<MenuModel>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _menuFuture = _apiService.getMenu(widget.restaurantId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<MenuModel>>(
        future: _menuFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFA34D37)));
          } else if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Không tải được thực đơn.'));
          }

          final categories = snapshot.data!;
          return Stack(
            children: [
              // Header Background
              Positioned(
                top: 0, left: 0, right: 0, height: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network('https://images.unsplash.com/photo-1544025162-d76694265947', fit: BoxFit.cover),
                    Container(color: Colors.black.withOpacity(0.6)),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        const Text('Thực Đơn', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(widget.restaurantName, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 16,
                      left: 16,
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.2),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                          padding: const EdgeInsets.only(left: 8),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              
              // Menu Content
              Positioned.fill(
                top: 180,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      return _buildCategory(categories[index]);
                    },
                  ),
                ),
              )
            ],
          );
        },
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => BookingScreen(
                    restaurantId: widget.restaurantId,
                    restaurantName: widget.restaurantName,
                    restaurantAddress: widget.restaurantAddress,
                    restaurantImage: widget.restaurantImage,
                  )));
                },
                icon: const Icon(Icons.calendar_month, color: Colors.white, size: 20),
                label: const Text('Đặt bàn ngay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA34D37),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 4,
                ),
              ),
            ),
          ),
          _buildCustomBottomNav(),
        ],
      ),
    );
  }

  Widget _buildCategory(MenuModel category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 4, height: 18, decoration: BoxDecoration(color: const Color(0xFFA34D37), borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 8),
            Text(category.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
          ],
        ),
        const SizedBox(height: 24),
        ...category.items.map((item) => _buildMenuItem(item)).toList(),
      ],
    );
  }

  Widget _buildMenuItem(MenuItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(item.imageUrl, width: 75, height: 75, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                    const SizedBox(width: 8),
                    Text('${_formatPrice(item.price)}đ', style: const TextStyle(color: Color(0xFFA34D37), fontWeight: FontWeight.bold, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item.description, style: const TextStyle(fontSize: 12, color: Colors.grey, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(double price) {
    String p = price.toStringAsFixed(0);
    if (p.length > 3) {
      p = p.substring(0, p.length - 3) + '.' + p.substring(p.length - 3);
    }
    return p;
  }

  Widget _buildCustomBottomNav() {
    return Container(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_filled, 'Trang chủ', false),
          _navItem(Icons.restaurant, 'Thực đơn', true),
          _navItem(Icons.receipt_long, 'Đơn đặt', false),
          _navItem(Icons.person_outline, 'Hồ sơ', false),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: isActive ? const Color(0xFFA34D37) : Colors.grey, size: 24),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: isActive ? const Color(0xFFA34D37) : Colors.grey, fontSize: 10, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class OwnerBottomNav extends StatelessWidget {
  final int currentIndex;
  const OwnerBottomNav({Key? key, this.currentIndex = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFD32F2F), // Red for owner theme
      unselectedItemColor: Colors.grey,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      onTap: (index) {
        if (index == 0 && currentIndex != 0) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Trang chủ'),
        BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Lịch đặt'),
        BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Thực đơn'),
        BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Cài đặt'),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class SharedBottomNav extends StatelessWidget {
  final int currentIndex;
  const SharedBottomNav({Key? key, this.currentIndex = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFFA34D37),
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
        BottomNavigationBarItem(icon: Icon(Icons.calendar_today_outlined), label: 'Đơn đặt'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Yêu thích'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Hồ sơ'),
      ],
    );
  }
}

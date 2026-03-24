import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../login_screen.dart';
import 'restaurant_profile_screen.dart';
import 'manage_tables_screen.dart';

class OwnerSettingsScreen extends StatefulWidget {
  const OwnerSettingsScreen({super.key});

  @override
  State<OwnerSettingsScreen> createState() => _OwnerSettingsScreenState();
}

class _OwnerSettingsScreenState extends State<OwnerSettingsScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await apiService.getProfile();
    if (mounted) setState(() { _profile = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final name = _profile?['full_name'] ?? 'Chủ nhà hàng';
    final email = apiService.currentUser?.email ?? '';
    final avatar = _profile?['avatar_url'];

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'CÀI ĐẶT',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF9F9F9),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Owner profile card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD32F2F), Color(0xFFB71C1C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD32F2F).withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          backgroundImage: avatar != null && avatar.isNotEmpty ? NetworkImage(avatar) : null,
                          child: avatar == null || avatar.isEmpty
                              ? const Icon(Icons.person, color: Colors.white, size: 32)
                              : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
                              const SizedBox(height: 4),
                              Text(email, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12)),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text('CHỦ NHÀ HÀNG', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantProfileScreen())),
                          icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  _sectionLabel('QUẢN LÝ NHÀ HÀNG'),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.store_outlined,
                    iconBg: const Color(0xFFFDECE9),
                    iconColor: const Color(0xFFD32F2F),
                    title: 'Hồ sơ nhà hàng',
                    subtitle: 'Tên, địa chỉ, giờ mở cửa, ảnh',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RestaurantProfileScreen())),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.table_restaurant_outlined,
                    iconBg: const Color(0xFFE8F5E9),
                    iconColor: Colors.green,
                    title: 'Quản lý sơ đồ bàn',
                    subtitle: 'Theo dõi trạng thái từng bàn',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageTablesScreen())),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.bar_chart,
                    iconBg: const Color(0xFFE3F2FD),
                    iconColor: Colors.blue,
                    title: 'Báo cáo doanh thu',
                    subtitle: 'Biểu đồ theo ngày/tuần/tháng',
                    onTap: () => _comingSoon(),
                    badge: 'Sắp ra mắt',
                  ),

                  const SizedBox(height: 24),
                  _sectionLabel('TÀI KHOẢN'),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.notifications_outlined,
                    iconBg: const Color(0xFFFFF9C4),
                    iconColor: Colors.orange,
                    title: 'Cài đặt thông báo',
                    subtitle: 'Nhận tin khi có đặt bàn mới',
                    onTap: () => _comingSoon(),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuTile(
                    icon: Icons.lock_outline,
                    iconBg: const Color(0xFFF3E5F5),
                    iconColor: Colors.purple,
                    title: 'Đổi mật khẩu',
                    subtitle: 'Bảo mật tài khoản của bạn',
                    onTap: () => _comingSoon(),
                  ),
                  const SizedBox(height: 24),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      label: const Text('Đăng xuất', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Colors.red, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(child: Text('Phiên bản Owner 1.0.0', style: TextStyle(color: Colors.grey[400], fontSize: 11))),
                ],
              ),
            ),
    );
  }

  void _comingSoon() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.rocket_launch, size: 48, color: Color(0xFFD32F2F)),
            const SizedBox(height: 12),
            const Text('Sắp ra mắt!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Tính năng này đang được phát triển', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await apiService.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _sectionLabel(String label) {
    return Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1));
  }

  Widget _buildMenuTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    String? badge,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.orange[100], borderRadius: BorderRadius.circular(6)),
                          child: Text(badge, style: const TextStyle(color: Colors.orange, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }
}

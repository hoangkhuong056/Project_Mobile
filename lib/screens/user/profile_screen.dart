import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/supabase_service.dart';
import '../../login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String _fullName = 'Khách viếng thăm';
  String _phone = 'Chưa cập nhật';
  String _avatarUrl = '';
  String? _selectedImagePath;
  String _newAvatarUrl = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await apiService.getProfile();
    if (mounted && profile != null) {
      setState(() {
        if (profile['full_name'] != null && profile['full_name'].toString().isNotEmpty) {
          _fullName = profile['full_name'];
        }
        if (profile['phone'] != null && profile['phone'].toString().isNotEmpty) {
          _phone = profile['phone'];
        }
        if (profile['avatar_url'] != null && profile['avatar_url'].toString().isNotEmpty) {
          _avatarUrl = profile['avatar_url'];
        }
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _showEditProfileForm() {
    final nameController = TextEditingController(text: _fullName);
    final phoneController = TextEditingController(text: _phone == 'Chưa cập nhật' ? '' : _phone);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              top: 20,
              left: 24,
              right: 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Drag indicator
                  Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Chỉnh sửa Hồ sơ',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Avatar picker
                  GestureDetector(
                    onTap: () async {
                      final picked = await _pickImage(ctx, setModalState);
                      if (picked != null) {
                        setModalState(() {
                          _selectedImagePath = picked.path;
                          _newAvatarUrl = '';
                        });
                      }
                    },
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: const Color(0xFFFDECE9),
                          backgroundImage: _selectedImagePath != null
                              ? FileImage(File(_selectedImagePath!))
                              : (_avatarUrl.isNotEmpty ? NetworkImage(_avatarUrl) : null) as ImageProvider?,
                          child: _selectedImagePath == null && _avatarUrl.isEmpty
                              ? const Icon(Icons.person, size: 50, color: Color(0xFFA34D37))
                              : null,
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFA34D37),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedImagePath != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Ảnh mới đã chọn',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Name field
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Họ và tên',
                      prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFA34D37)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFA34D37), width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Phone field
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Số điện thoại',
                      prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFFA34D37)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFA34D37), width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFA34D37),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _isSaving
                          ? null
                          : () async {
                              setModalState(() => _isSaving = true);

                              String? finalAvatarUrl;

                              // Upload ảnh mới nếu có
                              if (_selectedImagePath != null) {
                                final userId = apiService.currentUser?.id ?? '';
                                finalAvatarUrl = await apiService.uploadAvatar(userId, File(_selectedImagePath!));
                              }

                              final name = nameController.text.trim();
                              final phone = phoneController.text.trim();

                              final success = await apiService.updateProfile(
                                fullName: name.isNotEmpty ? name : _fullName,
                                phone: phone.isNotEmpty ? phone : _phone,
                                avatarUrl: finalAvatarUrl ?? _newAvatarUrl,
                              );

                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);

                              if (success && mounted) {
                                setState(() {
                                  if (name.isNotEmpty) _fullName = name;
                                  if (phone.isNotEmpty) _phone = phone;
                                  if (finalAvatarUrl != null) {
                                    _avatarUrl = finalAvatarUrl;
                                    _selectedImagePath = null;
                                  }
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Cập nhật hồ sơ thành công!'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Cập nhật thất bại. Vui lòng thử lại.'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            },
                      child: _isSaving
                          ? const SizedBox(
                              width: 22, height: 22,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'Lưu thay đổi',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      'Hủy bỏ',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<XFile?> _pickImage(BuildContext ctx, void Function(void Function()) setModalState) async {
    final picker = ImagePicker();

    // Chọn từ gallery
    final galleryImg = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (galleryImg != null) return galleryImg;

    // Chọn từ camera
    final cameraImg = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    return cameraImg;
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFA34D37)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await apiService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          'Hồ sơ Cá nhân',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF9F9F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFA34D37)))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  children: [
                    // Avatar + Name
                    GestureDetector(
                      onTap: _showEditProfileForm,
                      child: Column(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 55,
                                backgroundColor: const Color(0xFFFDECE9),
                                backgroundImage: _selectedImagePath != null
                                    ? FileImage(File(_selectedImagePath!)) as ImageProvider
                                    : (_avatarUrl.isNotEmpty ? NetworkImage(_avatarUrl) : null) as ImageProvider?,
                                child: _selectedImagePath == null && _avatarUrl.isEmpty
                                    ? const Icon(Icons.person, size: 55, color: Color(0xFFA34D37))
                                    : null,
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFA34D37),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                  ),
                                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _fullName,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _phone,
                            style: const TextStyle(color: Color(0xFFA34D37), fontSize: 14),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDECE9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Chạm để chỉnh sửa',
                              style: TextStyle(color: Color(0xFFA34D37), fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Info cards
                    _buildInfoCard(
                      icon: Icons.person_outline,
                      label: 'Họ và tên',
                      value: _fullName,
                      onTap: _showEditProfileForm,
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.phone_outlined,
                      label: 'Số điện thoại',
                      value: _phone,
                      onTap: _showEditProfileForm,
                    ),

                    const SizedBox(height: 32),

                    // Menu items
                    _buildMenuItem(Icons.payment, 'Phương thức thanh toán'),
                    const SizedBox(height: 12),
                    _buildMenuItem(Icons.notifications_none, 'Cài đặt thông báo'),
                    const SizedBox(height: 12),
                    _buildMenuItem(Icons.person_add_alt_1_outlined, 'Mời bạn bè'),
                    const SizedBox(height: 12),
                    _buildMenuItem(Icons.privacy_tip_outlined, 'Quyền riêng tư & Bảo mật'),

                    const SizedBox(height: 40),

                    // Logout
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout, color: Color(0xFFA34D37)),
                        label: const Text(
                          'Đăng xuất',
                          style: TextStyle(
                            color: Color(0xFFA34D37),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFDECE9),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    const Text(
                      'Phiên bản 2.4.0 (Build 124)',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECE9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFFA34D37), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFFDECE9),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFFA34D37), size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        onTap: () {},
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

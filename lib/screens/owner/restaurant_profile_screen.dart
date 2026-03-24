import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

class RestaurantProfileScreen extends StatefulWidget {
  const RestaurantProfileScreen({super.key});

  @override
  State<RestaurantProfileScreen> createState() => _RestaurantProfileScreenState();
}

class _RestaurantProfileScreenState extends State<RestaurantProfileScreen> {
  bool _loading = true;
  String? _restaurantId;
  String? _error;

  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _openHoursController;
  late final TextEditingController _phoneController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _coverUrlController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _openHoursController = TextEditingController();
    _phoneController = TextEditingController();
    _descriptionController = TextEditingController();
    _coverUrlController = TextEditingController();
    _init();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _openHoursController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    _coverUrlController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rid = await apiService.getOwnerRestaurantId();
      if (!mounted) return;
      if (rid == null) {
        setState(() {
          _error = 'Tài khoản chưa được liên kết với nhà hàng.';
          _loading = false;
        });
        return;
      }
      _restaurantId = rid;
      final data = await apiService.getRestaurantById(rid);
      if (!mounted) return;

      _nameController.text = (data?['name'] ?? '').toString();
      _addressController.text = (data?['address'] ?? '').toString();
      _openHoursController.text = (data?['open_hours'] ?? '').toString();
      _phoneController.text = (data?['phone'] ?? '').toString();
      _descriptionController.text = (data?['description'] ?? '').toString();

      final thumbs = (data?['thumbnails'] as List?)?.cast<dynamic>() ?? const [];
      _coverUrlController.text = thumbs.isNotEmpty ? thumbs.first.toString() : '';

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Không thể tải dữ liệu: $e';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_restaurantId == null) return;
    setState(() => _loading = true);

    final cover = _coverUrlController.text.trim();
    final ok = await apiService.updateRestaurant(
      restaurantId: _restaurantId!,
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      openHours: _openHoursController.text.trim(),
      phone: _phoneController.text.trim(),
      description: _descriptionController.text.trim(),
      thumbnails: cover.isEmpty ? <String>[] : <String>[cover],
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã lưu thay đổi')),
      );
      await _init();
    } else {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lưu thất bại. Vui lòng thử lại.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          'Hồ sơ Nhà hàng',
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
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.store_mall_directory_outlined, size: 72, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _init,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: _coverUrlController.text.trim().isEmpty
                                  ? Container(
                                      width: 110,
                                      height: 110,
                                      color: const Color(0xFFFDECE9),
                                      child: const Icon(Icons.storefront, color: Color(0xFFD32F2F), size: 40),
                                    )
                                  : Image.network(
                                      _coverUrlController.text.trim(),
                                      width: 110,
                                      height: 110,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 110,
                                        height: 110,
                                        color: const Color(0xFFFDECE9),
                                        child: const Icon(Icons.storefront, color: Color(0xFFD32F2F), size: 40),
                                      ),
                                    ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(color: Color(0xFFD32F2F), shape: BoxShape.circle),
                              child: const Icon(Icons.edit, color: Colors.white, size: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          _nameController.text.isEmpty ? 'Nhà hàng' : _nameController.text,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildSectionHeader('THÔNG TIN CƠ BẢN'),
                      const SizedBox(height: 12),
                      _buildInput(label: 'Tên nhà hàng', controller: _nameController),
                      const SizedBox(height: 12),
                      _buildInput(label: 'Địa chỉ', controller: _addressController, icon: Icons.location_on_outlined),
                      const SizedBox(height: 12),
                      _buildInput(label: 'Giờ mở cửa', controller: _openHoursController, hint: '08:00 - 22:00'),
                      const SizedBox(height: 12),
                      _buildInput(label: 'Số điện thoại', controller: _phoneController, keyboardType: TextInputType.phone),
                      const SizedBox(height: 12),
                      _buildInput(label: 'Ảnh đại diện/cover (URL)', controller: _coverUrlController, hint: 'https://...'),
                      const SizedBox(height: 12),
                      _buildInput(
                        label: 'Mô tả',
                        controller: _descriptionController,
                        hint: 'Giới thiệu ngắn về nhà hàng...',
                        maxLines: 4,
                      ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD32F2F),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            'Lưu thay đổi',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
      bottomNavigationBar: null,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD32F2F), letterSpacing: 1),
      ),
    );
  }

  Widget _buildInput({
    required String label,
    required TextEditingController controller,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon, size: 18, color: const Color(0xFFD32F2F)) : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
        ),
      ],
    );
  }
}

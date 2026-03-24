import 'package:flutter/material.dart';
import '../../models/menu_model.dart';
import '../../services/supabase_service.dart';

class OwnerMenuScreen extends StatefulWidget {
  const OwnerMenuScreen({super.key});

  @override
  State<OwnerMenuScreen> createState() => _OwnerMenuScreenState();
}

class _OwnerMenuScreenState extends State<OwnerMenuScreen> {
  List<MenuModel> _menus = [];
  String? _restaurantId;
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _restaurantLite;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() { _loading = true; _error = null; });
    final rid = await apiService.getOwnerRestaurantId();
    if (!mounted) return;
    if (rid == null) {
      setState(() { _loading = false; });
      await _pickAndLinkRestaurant();
      return;
    }
    _restaurantId = rid;
    await _loadRestaurantLite();
    await _loadMenu();
  }

  Future<void> _loadRestaurantLite() async {
    if (_restaurantId == null) return;
    final list = await apiService.getRestaurantsLite();
    final match = list.where((r) => r['id']?.toString() == _restaurantId).toList();
    if (mounted) {
      setState(() {
        _restaurantLite = match.isNotEmpty ? match.first : null;
      });
    }
  }

  Future<void> _pickAndLinkRestaurant() async {
    setState(() { _loading = true; _error = null; });
    final list = await apiService.getRestaurantsLite();
    if (!mounted) return;
    setState(() { _loading = false; });

    if (list.isEmpty) {
      setState(() {
        _error = 'Không tìm thấy nhà hàng trong hệ thống.\nHãy seed dữ liệu hoặc tạo nhà hàng trước.';
      });
      return;
    }

    final selectedId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(width: 44, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(20))),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.store_mall_directory_outlined, color: Color(0xFFD32F2F)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text('Chọn nhà hàng để quản lý', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey[200]),
                    itemBuilder: (_, i) {
                      final r = list[i];
                      final id = r['id']?.toString() ?? '';
                      final name = r['name']?.toString() ?? 'Nhà hàng';
                      final address = r['address']?.toString() ?? '';
                      final thumbs = (r['thumbnails'] as List?)?.cast<dynamic>() ?? const [];
                      final cover = thumbs.isNotEmpty ? thumbs.first.toString() : '';

                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: cover.isEmpty
                              ? Container(
                                  width: 46,
                                  height: 46,
                                  color: const Color(0xFFFDECE9),
                                  child: const Icon(Icons.storefront, color: Color(0xFFD32F2F)),
                                )
                              : Image.network(
                                  cover,
                                  width: 46,
                                  height: 46,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 46,
                                    height: 46,
                                    color: const Color(0xFFFDECE9),
                                    child: const Icon(Icons.storefront, color: Color(0xFFD32F2F)),
                                  ),
                                ),
                        ),
                        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: address.isEmpty
                            ? null
                            : Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context, id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (selectedId == null || selectedId.isEmpty) {
      setState(() { _error = 'Bạn chưa chọn nhà hàng để liên kết.'; });
      return;
    }

    setState(() { _loading = true; _error = null; });
    final ok = await apiService.setOwnerRestaurantId(selectedId);
    if (!mounted) return;

    if (!ok) {
      setState(() { _loading = false; _error = 'Liên kết nhà hàng thất bại. Vui lòng thử lại.'; });
      return;
    }

    _restaurantId = selectedId;
    await _loadRestaurantLite();
    await _loadMenu();
  }

  Future<void> _loadMenu() async {
    if (_restaurantId == null) return;
    setState(() { _loading = true; });
    final menus = await apiService.getMenu(_restaurantId!);
    if (mounted) setState(() { _menus = menus; _loading = false; });
  }

  void _showMenuForm({MenuItem? item, String? currentCategory}) {
    final nameController = TextEditingController(text: item?.name);
    final descController = TextEditingController(text: item?.description);
    final priceController = TextEditingController(text: item?.price.toString());
    final imageController = TextEditingController(text: item?.imageUrl);
    final categoryController = TextEditingController(text: currentCategory);

    final isEdit = item != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom, top: 20, left: 16, right: 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isEdit ? 'Sửa món ăn' : 'Thêm món ăn mới',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Danh mục (vd: Khai vị, Đồ uống)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Tên món', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Mô tả', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Giá (VND)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(labelText: 'Link ảnh (URL)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
                  onPressed: () async {
                    final price = double.tryParse(priceController.text) ?? 0;
                    final category = categoryController.text.trim().isEmpty ? 'Khác' : categoryController.text.trim();
                    
                    final newItem = MenuItem(
                      id: item?.id,
                      name: nameController.text.trim(),
                      description: descController.text.trim(),
                      price: price,
                      imageUrl: imageController.text.trim(),
                    );

                    Navigator.pop(context);

                    if (isEdit && item.id != null) {
                      await apiService.updateMenuItem(item.id!, category, newItem);
                    } else {
                      await apiService.addMenuItem(_restaurantId!, category, newItem);
                    }
                    _loadMenu();
                  },
                  child: Text(isEdit ? 'Cập nhật' : 'Thêm mới', style: const TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _deleteItem(String id) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa?'),
        content: const Text('Sau khi xóa không thể khôi phục.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Xóa', style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );
    if (result == true) {
      await apiService.deleteMenuItem(id);
      _loadMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('QUẢN LÝ MENU', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
            if (_restaurantLite?['name'] != null)
              Text(
                _restaurantLite!['name'].toString(),
                style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Đổi nhà hàng',
            onPressed: _pickAndLinkRestaurant,
            icon: const Icon(Icons.swap_horiz, color: Color(0xFFD32F2F)),
          ),
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () async {
              await _loadRestaurantLite();
              await _loadMenu();
            },
            icon: const Icon(Icons.refresh, color: Color(0xFFD32F2F)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD32F2F),
        onPressed: () => _showMenuForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading && _menus.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD32F2F)))
          : _error != null
              ? Center(child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.grey),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 16),
                    ElevatedButton(onPressed: _init, child: const Text('Thử lại')),
                  ],
                ))
              : _menus.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.restaurant_menu_outlined, size: 72, color: Colors.grey[300]),
                            const SizedBox(height: 12),
                            const Text('Chưa có món ăn nào trong thực đơn.', style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 14),
                            OutlinedButton.icon(
                              onPressed: _pickAndLinkRestaurant,
                              icon: const Icon(Icons.link, color: Color(0xFFD32F2F)),
                              label: const Text('Kết nối/Đổi nhà hàng', style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFD32F2F))),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _menus.length,
                      itemBuilder: (context, i) {
                        final category = _menus[i];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(category.categoryName, 
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFD32F2F))),
                            ),
                            ...category.items.map((item) {
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(color: Colors.grey[200]!),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(12),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: item.imageUrl.isNotEmpty
                                        ? Image.network(item.imageUrl, width: 60, height: 60, fit: BoxFit.cover, 
                                            errorBuilder: (_,__,___) => Container(width: 60, height: 60, color: Colors.grey[100], child: const Icon(Icons.fastfood, color: Colors.grey)))
                                        : Container(width: 60, height: 60, color: Colors.grey[100], child: const Icon(Icons.fastfood, color: Colors.grey)),
                                  ),
                                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Text('${item.price.toStringAsFixed(0)} đ', 
                                          style: const TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 2),
                                      Text(item.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _showMenuForm(item: item, currentCategory: category.categoryName);
                                      } else if (value == 'delete') {
                                        if (item.id != null) _deleteItem(item.id!);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Sửa')])),
                                      const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Xóa', style: TextStyle(color: Colors.red))])),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),
    );
  }
}

import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';
import '../main.dart';

// ============================================================
// SUPABASE SERVICE – Kết nối thật với Supabase
// ============================================================

class SupabaseService {
  // -------------------------------------------------------
  // AUTH
  // -------------------------------------------------------

  /// Đăng nhập bằng email + password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Đăng ký tài khoản mới
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    return await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        if (phone != null) 'phone': phone,
      },
    );
  }

  /// Đăng xuất
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  /// Gửi email đặt lại mật khẩu
  Future<bool> resetPassword(String email) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
      return true;
    } catch (e) {
      print('[SupabaseService] resetPassword error: $e');
      return false;
    }
  }

  /// Cập nhật mật khẩu mới (sau khi click link trong email)
  Future<bool> updatePassword(String newPassword) async {
    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      return true;
    } catch (e) {
      print('[SupabaseService] updatePassword error: $e');
      return false;
    }
  }

  /// Lấy user hiện tại
  User? get currentUser => supabase.auth.currentUser;

  /// Kiểm tra đã đăng nhập chưa
  bool get isLoggedIn => supabase.auth.currentUser != null;

  /// Stream trạng thái auth (để lắng nghe thay đổi)
  Stream<AuthState> get authStateChanges => supabase.auth.onAuthStateChange;

  // -------------------------------------------------------
  // RESTAURANTS
  // -------------------------------------------------------

  /// Lấy danh sách nhà hàng (có hỗ trợ tìm kiếm và lọc)
  Future<List<RestaurantModel>> getRestaurants({
    String? query,
    Map<String, dynamic>? filters,
  }) async {
    try {
      var queryBuilder = supabase.from('restaurants').select();

      if (query != null && query.isNotEmpty) {
        // Tìm kiếm theo tên hoặc địa chỉ (dùng ilike để không phân biệt hoa/thường)
        queryBuilder = queryBuilder.or(
          'name.ilike.%$query%,address.ilike.%$query%',
        );
      }

      final response = await queryBuilder.order('is_promoted', ascending: false);

      List<RestaurantModel> restaurants =
          (response as List).map((json) => RestaurantModel.fromJson(json)).toList();

      // Lọc theo filter phía client nếu có
      if (filters != null) {
        final tags = filters['tags'] as List<String>? ?? [];
        final sortBy = filters['sortBy'] as String? ?? 'Đánh giá';

        if (tags.isNotEmpty) {
          restaurants = restaurants.where((r) {
            return tags.any((filter) =>
              r.category.contains(filter) ||
              r.tags.contains(filter) ||
              r.amenities.contains(filter) ||
              (filter == 'Ngoài trời' && (r.tags.contains('Gió biển') || r.amenities.contains('Không gian ngoài trời'))) ||
              (filter == 'Lãng Mạn' && r.category.contains('Lãng Mạn')) ||
              (filter == 'Bình Dân' && r.priceRange == r'$') ||
              (filter == 'Sang Trọng' && r.priceRange == r'$$$'),
            );
          }).toList();
        }

        // Áp dụng sắp xếp
        if (sortBy == 'Khoảng cách') {
          restaurants.sort((a, b) => a.distance.compareTo(b.distance));
        } else if (sortBy == 'Đánh giá') {
          restaurants.sort((a, b) => b.rating.compareTo(a.rating));
        }
      }

      return restaurants;
    } catch (e) {
      print('[SupabaseService] getRestaurants error: $e');
      // Fallback: nếu bảng chưa tồn tại hoặc lỗi, trả mock data
      return _mockService.getRestaurants(query: query, filters: filters);
    }
  }

  /// Lấy chi tiết nhà hàng theo ID
  Future<RestaurantModel> getRestaurantDetails(String id) async {
    try {
      final response = await supabase
          .from('restaurants')
          .select()
          .eq('id', id)
          .single();
      return RestaurantModel.fromJson(response);
    } catch (e) {
      print('[SupabaseService] getRestaurantDetails error: $e');
      return _mockService.getRestaurantDetails(id);
    }
  }

  // -------------------------------------------------------
  // REVIEWS & RATINGS
  // -------------------------------------------------------

  Future<List<ReviewModel>> getReviews(String restaurantId) async {
    try {
      final response = await supabase
          .from('reviews')
          .select('*, profiles(full_name, avatar_url)')
          .eq('restaurant_id', restaurantId)
          .order('created_at', ascending: false);
      return (response as List).map((e) => ReviewModel.fromJson(e)).toList();
    } catch (e) {
      print('[SupabaseService] getReviews error: $e');
      return [];
    }
  }

  Future<bool> addReview({
    required String restaurantId,
    required double rating,
    required String comment,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return false;
      await supabase.from('reviews').insert({
        'restaurant_id': restaurantId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
      });
      return true;
    } catch (e) {
      print('[SupabaseService] addReview error: $e');
      return false;
    }
  }

  // -------------------------------------------------------
  // MENU
  // -------------------------------------------------------

  /// Lấy menu theo restaurant ID
  Future<List<MenuModel>> getMenu(String restaurantId) async {
    try {
      // Lấy menu items của nhà hàng, nhóm theo category_name
      final response = await supabase
          .from('menu_items')
          .select()
          .eq('restaurant_id', restaurantId)
          .order('category_name');

      final items = response as List;

      // Nhóm theo category_name
      final Map<String, List<MenuItem>> grouped = {};
      for (final item in items) {
        final cat = item['category_name'] as String? ?? 'Khác';
        grouped.putIfAbsent(cat, () => []);
        grouped[cat]!.add(MenuItem.fromJson(item));
      }

      return grouped.entries
          .map((e) => MenuModel(categoryName: e.key, items: e.value))
          .toList();
    } catch (e) {
      print('[SupabaseService] getMenu error: $e');
      return _mockService.getMenu(restaurantId);
    }
  }

  /// Thêm món ăn mới (Owner)
  Future<bool> addMenuItem(String restaurantId, String categoryName, MenuItem item) async {
    try {
      await supabase.from('menu_items').insert({
        'restaurant_id': restaurantId,
        'category_name': categoryName,
        'name': item.name,
        'description': item.description,
        'price': item.price,
        'image_url': item.imageUrl,
      });
      return true;
    } catch (e) {
      print('[SupabaseService] addMenuItem error: $e');
      return false;
    }
  }

  /// Cập nhật món ăn (Owner)
  Future<bool> updateMenuItem(String itemId, String categoryName, MenuItem item) async {
    try {
      await supabase.from('menu_items').update({
        'category_name': categoryName,
        'name': item.name,
        'description': item.description,
        'price': item.price,
        'image_url': item.imageUrl,
      }).eq('id', itemId);
      return true;
    } catch (e) {
      print('[SupabaseService] updateMenuItem error: $e');
      return false;
    }
  }

  /// Xóa món ăn (Owner)
  Future<bool> deleteMenuItem(String itemId) async {
    try {
      await supabase.from('menu_items').delete().eq('id', itemId);
      return true;
    } catch (e) {
      print('[SupabaseService] deleteMenuItem error: $e');
      return false;
    }
  }

  // -------------------------------------------------------
  // BOOKINGS
  // -------------------------------------------------------

  /// Tạo đặt bàn mới
  Future<bool> createBooking(BookingModel booking) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('Chưa đăng nhập');

      await supabase.from('bookings').insert({
        'user_id': userId,
        'restaurant_id': booking.restaurantId,
        'date': booking.date,
        'time_slot': booking.timeSlot,
        'table_type': booking.tableType,
        'guest_count': booking.guestCount,
        'note': booking.note,
        'status': 'pending',
      });
      return true;
    } catch (e) {
      print('[SupabaseService] createBooking error: $e');
      return false;
    }
  }

  /// Lấy tất cả booking của user hiện tại
  Future<List<BookingModel>> getMyBookings() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return [];

      // Thử join với restaurants để lấy tên + ảnh
      try {
        final response = await supabase
            .from('bookings')
            .select('*, restaurants(name, thumbnails, address)')
            .eq('user_id', userId)
            .order('created_at', ascending: false);
        return (response as List).map((json) => BookingModel.fromJson(json)).toList();
      } catch (_) {
        // Nếu join thất bại (vd: restaurant_id không match), lấy bookings không join
        final response = await supabase
            .from('bookings')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
        return (response as List).map((json) => BookingModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('[SupabaseService] getMyBookings error: $e');
      return [];
    }
  }

  /// Lấy tất cả booking của nhà hàng (dành cho owner)
  Future<List<BookingModel>> getOwnerBookings(String restaurantId) async {
    try {
      final response = await supabase
          .from('bookings')
          .select()
          .eq('restaurant_id', restaurantId)
          .order('created_at', ascending: false);

      return (response as List).map((json) {
        // Ánh xạ data profile user gộp vào booking object nếu cần thiết (Optional tùy logic app)
        return BookingModel.fromJson(json);
      }).toList();
    } catch (e) {
      print('[SupabaseService] getOwnerBookings error: $e');
      return [];
    }
  }

  /// Cập nhật trạng thái booking (để owner Confirm hoặc Cancel)
  Future<bool> updateBookingStatus(String bookingId, String status) async {
    try {
      await supabase
          .from('bookings')
          .update({'status': status})
          .eq('id', bookingId);
      return true;
    } catch (e) {
      print('[SupabaseService] updateBookingStatus error: $e');
      return false;
    }
  }

  /// Hủy đặt bàn theo ID (User hủy)
  Future<bool> cancelBooking(String bookingId) async {
    try {
      await supabase
          .from('bookings')
          .update({'status': 'cancelled'})
          .eq('id', bookingId);
      return true;
    } catch (e) {
      print('[SupabaseService] cancelBooking error: $e');
      return false;
    }
  }

  // -------------------------------------------------------
  // USER PROFILE
  // -------------------------------------------------------

  /// Upload avatar lên Supabase Storage, trả về URL công khai
  /// [file] = File object từ ảnh đã chọn, [userId] = ID user
  Future<String?> uploadAvatar(String userId, File file) async {
    try {
      final path = 'avatars/$userId';
      await supabase.storage.from('avatars').upload(path, file);
      return supabase.storage.from('avatars').getPublicUrl(path);
    } catch (e) {
      print('[SupabaseService] uploadAvatar error: $e');
      return null;
    }
  }

  /// Lấy thông tin profile user hiện tại
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return null;

      final response = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('[SupabaseService] getProfile error: $e');
      return null;
    }
  }

  /// Cập nhật profile
  Future<bool> updateProfile({
    required String fullName,
    String? phone,
    String? avatarUrl,
  }) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return false;

      await supabase.from('profiles').upsert({
        'id': userId,
        'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
      });
      return true;
    } catch (e) {
      print('[SupabaseService] updateProfile error: $e');
      return false;
    }
  }

  /// Lấy restaurant_id của owner hiện tại từ profile
  Future<String?> getOwnerRestaurantId() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return null;

      final response = await supabase
          .from('profiles')
          .select('restaurant_id')
          .eq('id', userId)
          .maybeSingle();

      return response?['restaurant_id']?.toString();
    } catch (e) {
      print('[SupabaseService] getOwnerRestaurantId error: $e');
      return null;
    }
  }

  Future<bool> setOwnerRestaurantId(String restaurantId) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return false;

      await supabase.from('profiles').upsert({
        'id': userId,
        'restaurant_id': restaurantId,
      });
      return true;
    } catch (e) {
      print('[SupabaseService] setOwnerRestaurantId error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getRestaurantsLite() async {
    try {
      final response = await supabase
          .from('restaurants')
          .select('id, name, address, thumbnails')
          .order('name');
      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('[SupabaseService] getRestaurantsLite error: $e');
      return [];
    }
  }

  /// Lấy thông tin nhà hàng theo ID
  Future<Map<String, dynamic>?> getRestaurantById(String restaurantId) async {
    try {
      final response = await supabase
          .from('restaurants')
          .select()
          .eq('id', restaurantId)
          .maybeSingle();
      return response;
    } catch (e) {
      print('[SupabaseService] getRestaurantById error: $e');
      return null;
    }
  }

  // -------------------------------------------------------
  // OWNER: UPDATE RESTAURANT
  // -------------------------------------------------------

  Future<bool> updateRestaurant({
    required String restaurantId,
    String? name,
    String? address,
    String? openHours,
    String? phone,
    String? description,
    String? priceRange,
    List<String>? thumbnails,
    List<String>? category,
    List<String>? tags,
    List<String>? amenities,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (address != null) updates['address'] = address;
      if (openHours != null) updates['open_hours'] = openHours;
      if (phone != null) updates['phone'] = phone;
      if (description != null) updates['description'] = description;
      if (priceRange != null) updates['price_range'] = priceRange;
      if (thumbnails != null) updates['thumbnails'] = thumbnails;
      if (category != null) updates['category'] = category;
      if (tags != null) updates['tags'] = tags;
      if (amenities != null) updates['amenities'] = amenities;

      if (updates.isEmpty) return true;

      await supabase.from('restaurants').update(updates).eq('id', restaurantId);
      return true;
    } catch (e) {
      print('[SupabaseService] updateRestaurant error: $e');
      return false;
    }
  }

  // -------------------------------------------------------
  // FAVORITES
  // -------------------------------------------------------

  /// Lấy danh sách ID nhà hàng yêu thích
  Future<List<String>> getFavorites() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return [];

      final response = await supabase
          .from('favorites')
          .select('restaurant_id')
          .eq('user_id', userId);

      return (response as List)
          .map((item) => item['restaurant_id'] as String)
          .toList();
    } catch (e) {
      print('[SupabaseService] getFavorites error: $e');
      return [];
    }
  }

  /// Lấy danh sách các nhà hàng (RestaurantModel) được yêu thích
  Future<List<RestaurantModel>> getFavoriteRestaurants() async {
    try {
      final userId = currentUser?.id;
      if (userId == null) return [];

      final response = await supabase
          .from('favorites')
          .select('restaurant_id, restaurants(*)')
          .eq('user_id', userId);

      return (response as List)
          .map((item) => RestaurantModel.fromJson(item['restaurants']))
          .toList();
    } catch (e) {
      print('[SupabaseService] getFavoriteRestaurants error: $e');
      return [];
    }
  }

  /// Toggle yêu thích (Thêm nếu chưa có, xóa nếu đã có)
  Future<bool> toggleFavorite(String restaurantId) async {
    try {
      final userId = currentUser?.id;
      if (userId == null) throw Exception('Chưa đăng nhập');

      // Kiểm tra xem đã yêu thích chưa
      final existing = await supabase
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .eq('restaurant_id', restaurantId)
          .maybeSingle();

      if (existing != null) {
        // Nếu đã có -> Xóa bỏ (Bỏ tym)
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', userId)
            .eq('restaurant_id', restaurantId);
        return false; // Trả về false nghĩa là không còn là favorite
      } else {
        // Nếu chưa có -> Thêm vào (Thêm tym)
        await supabase.from('favorites').insert({
          'user_id': userId,
          'restaurant_id': restaurantId,
        });
        return true; // Trả về true nghĩa là đã thêm thành favorite
      }
    } catch (e) {
      print('[SupabaseService] toggleFavorite error: $e');
      return false;
    }
  }

  // -------------------------------------------------------
  // MOCK FALLBACK (dùng khi chưa có data trên Supabase)
  // -------------------------------------------------------
  final _mockService = _InternalMock();
}

// ============================================================
// Singleton instance toàn cục – dùng trong toàn app
// ============================================================
final apiService = SupabaseService();

// ============================================================
// Mock nội bộ – fallback khi Supabase chưa có data
// ============================================================
class _InternalMock {
  final List<RestaurantModel> _restaurants = [
    RestaurantModel(
      id: '1',
      name: 'Tàu Hoa Hoa - Hải Sản Tươi Sống',
      rating: 4.8,
      reviewCount: 342,
      address: 'Đường Nguyễn Dữ, Hải Cảng, TP. Quy Nhơn',
      distance: 1.5,
      priceRange: r'$$',
      category: ['Hải Sản', 'Bình Dân'],
      thumbnails: [
        'https://images.unsplash.com/photo-1544148103-0773bf10d330?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Hải sản tươi', 'Không gian rộng', 'Gió biển'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe ô tô rộng', 'Ghế trẻ em', 'Thanh toán thẻ', 'Máy lạnh'],
      description: 'Nhà hàng hải sản nổi tiếng giữa lòng Quy Nhơn với nguồn hải sản tươi sống được đánh bắt hàng ngày.',
      openHours: '09:00 - 22:00',
      phone: '0256 3822 888',
      isPromoted: true,
      promoLabel: 'Giảm 15%',
    ),
    RestaurantModel(
      id: '2',
      name: 'Bánh Xèo Tôm Nhảy Gia Vỹ',
      rating: 4.6,
      reviewCount: 218,
      address: '14 Diên Hồng, Lê Hồng Phong, TP. Quy Nhơn',
      distance: 2.1,
      priceRange: r'$',
      category: ['Đặc Sản', 'Ăn Vặt'],
      thumbnails: [
        'https://images.unsplash.com/photo-1514933651103-005eec06c04b?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Đặc sản Bình Định', 'Bình dân', 'Menu đa dạng'],
      amenities: ['Chỗ đỗ xe máy', 'Ghế trẻ em', 'Mua mang về', 'Thanh toán mã QR'],
      description: 'Thương hiệu bánh xèo tôm nhảy lâu đời nhất Quy Nhơn với hơn 20 năm phục vụ.',
      openHours: '10:00 - 21:00',
      phone: '0256 3811 234',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '3',
      name: 'Surf Bar Quy Nhơn',
      rating: 4.9,
      reviewCount: 487,
      address: 'Bờ biển Xuân Diệu, TP. Quy Nhơn',
      distance: 0.8,
      priceRange: r'$$$',
      category: ['Bar/Pub', 'Lãng Mạn'],
      thumbnails: [
        'https://th.bing.com/th/id/R.986cbfa24d228002db369270317e323d?rik=%2fqp5ZF4MrJrnLw&pid=ImgRaw&r=0',
        'https://images.unsplash.com/photo-1532634922-8fe0b757fb13?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Lãng mạn', 'Chill', 'Sát biển', 'Sunset view'],
      amenities: ['Wifi miễn phí', 'Quầy Bar', 'View biển', 'Được mang thú cưng', 'Âm nhạc sống'],
      description: 'Quầy bar biển đẹp nhất Quy Nhơn nằm ngay sát mép nước.',
      openHours: '15:00 - 23:30',
      phone: '0905 123 456',
      isPromoted: true,
      promoLabel: 'HOT',
    ),
    RestaurantModel(
      id: '4',
      name: 'Nhà Hàng Hướng Dương - Eo Gió',
      rating: 4.7,
      reviewCount: 156,
      address: 'Eo Gió, Nhơn Lý, TP. Quy Nhơn',
      distance: 20.5,
      priceRange: r'$$$',
      category: ['Hải Sản', 'Sang Trọng'],
      thumbnails: [
        'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1560611588-163f295eb145?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Cảnh đẹp', 'Eo Gió', 'Hải sản cao cấp'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe ô tô', 'Phòng VIP', 'Hỗ trợ xe điện', 'View núi biển'],
      description: 'Nhà hàng sang trọng tại điểm du lịch Eo Gió nổi tiếng.',
      openHours: '08:00 - 22:00',
      phone: '0256 3847 567',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '5',
      name: 'Cơm Niêu Bình Định',
      rating: 4.5,
      reviewCount: 293,
      address: '52 Trần Phú, Lê Lợi, TP. Quy Nhơn',
      distance: 1.2,
      priceRange: r'$',
      category: ['Cơm Việt', 'Gia Đình'],
      thumbnails: [
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Ẩm thực Bình Định', 'Cơm niêu', 'Gia đình'],
      amenities: ['Wifi miễn phí', 'Chỗ đỗ xe máy', 'Ghế trẻ em', 'Điều hòa'],
      description: 'Nhà hàng cơm niêu chính hiệu Bình Định với công thức gia truyền 3 đời.',
      openHours: '10:30 - 21:30',
      phone: '0256 3899 111',
      isPromoted: false,
    ),
    RestaurantModel(
      id: '6',
      name: 'Nem Chợ Huyện & Bún Bò Quy Nhơn',
      rating: 4.4,
      reviewCount: 521,
      address: '78 Nguyễn Thái Học, TP. Quy Nhơn',
      distance: 0.6,
      priceRange: r'$',
      category: ['Bún/Phở', 'Ăn Sáng'],
      thumbnails: [
        'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1498654896293-37aacf113fd9?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Đặc sản nẫu', 'Bún bò', 'Nem chợ huyện'],
      amenities: ['Chỗ đỗ xe máy', 'Không gian thoáng', 'Mang về'],
      description: 'Món bún bò Quy Nhơn nổi tiếng với nước dùng trong thanh ngọt.',
      openHours: '06:00 - 14:00',
      phone: '0905 678 901',
      isPromoted: true,
      promoLabel: 'Đặc biệt',
    ),
    RestaurantModel(
      id: '7',
      name: 'Sky Lounge FLC Quy Nhơn',
      rating: 4.8,
      reviewCount: 89,
      address: 'Khu nghỉ dưỡng FLC, Ghềnh Ráng, TP. Quy Nhơn',
      distance: 5.2,
      priceRange: r'$$$',
      category: ['Sang Trọng', 'Lãng Mạn'],
      thumbnails: [
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['5 sao', 'Sunset view', 'Fine dining'],
      amenities: ['Wifi miễn phí', 'Valet parking', 'Phòng VIP', 'Piano sống', 'Dress code'],
      description: 'Nhà hàng fine dining tại tầng cao của resort 5 sao FLC Quy Nhơn.',
      openHours: '18:00 - 23:00',
      phone: '0256 3888 999',
      isPromoted: true,
      promoLabel: '5★',
    ),
    RestaurantModel(
      id: '8',
      name: 'Quán Gỏi Cá Mai - Mực Nướng',
      rating: 4.6,
      reviewCount: 374,
      address: 'Khu du lịch Ghềnh Ráng, TP. Quy Nhơn',
      distance: 4.8,
      priceRange: r'$$',
      category: ['Hải Sản', 'Đặc Sản'],
      thumbnails: [
        'https://images.unsplash.com/photo-1579027989536-b7b1f875659b?auto=format&fit=crop&q=80&w=800',
        'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&q=80&w=800',
      ],
      tags: ['Gỏi cá mai', 'Mực nướng', 'View biển Ghềnh Ráng'],
      amenities: ['Wifi miễn phí', 'View biển', 'Chỗ đỗ xe', 'Không gian ngoài trời'],
      description: 'Quán nổi tiếng với gỏi cá mai - đặc sản độc quyền của vùng biển Quy Nhơn.',
      openHours: '09:00 - 21:00',
      phone: '0905 234 567',
      isPromoted: false,
    ),
  ];

  final Map<String, List<MenuModel>> _menus = {
    '1': [
      MenuModel(
        categoryName: 'Hải Sản Tươi Sống',
        items: [
          MenuItem(name: 'Ghẹ hấp bia', description: 'Ghẹ sống hấp gừng bia thơm lừng', price: 450000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Hàu nướng mỡ hành', description: 'Hàu sữa tươi nướng mỡ hành', price: 90000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Tôm hùm hấp', description: 'Tôm hùm tươi hấp sả (300g/con)', price: 850000, imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
      MenuModel(
        categoryName: 'Đồ Uống',
        items: [
          MenuItem(name: 'Bia Tiger lon', description: '', price: 25000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Nước ngọt', description: '', price: 15000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
    ],
    '2': [
      MenuModel(
        categoryName: 'Bánh Xèo',
        items: [
          MenuItem(name: 'Bánh xèo tôm nhảy', description: 'Đặc sản Bình Định', price: 35000, imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Bánh xèo bò', description: 'Thịt bò mềm ngon', price: 40000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
    ],
    '3': [
      MenuModel(
        categoryName: 'Cocktail & Mocktail',
        items: [
          MenuItem(name: 'Sunset Quy Nhon', description: 'Cocktail đặc trưng Surf Bar', price: 155000, imageUrl: 'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&q=80&w=400'),
          MenuItem(name: 'Mojito Biển', description: 'Mint, chanh tươi, soda mát lạnh', price: 120000, imageUrl: 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?auto=format&fit=crop&q=80&w=400'),
        ],
      ),
    ],
  };

  Future<List<RestaurantModel>> getRestaurants({String? query, Map<String, dynamic>? filters}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    List<RestaurantModel> result = _restaurants;
    
    if (query != null && query.isNotEmpty) {
      final q = query.toLowerCase();
      result = result.where((r) =>
        r.name.toLowerCase().contains(q) ||
        r.address.toLowerCase().contains(q) ||
        r.tags.any((t) => t.toLowerCase().contains(q)) ||
        r.category.any((c) => c.toLowerCase().contains(q))
      ).toList();
    }

    if (filters != null) {
      final tags = filters['tags'] as List<String>? ?? [];
      final sortBy = filters['sortBy'] as String? ?? 'Đánh giá';

      if (tags.isNotEmpty) {
        result = result.where((r) =>
          tags.any((f) =>
            r.category.contains(f) ||
            r.tags.contains(f) ||
            r.amenities.contains(f) ||
            (f == 'Bình Dân' && r.priceRange == r'$') ||
            (f == 'Sang Trọng' && r.priceRange == r'$$$')
          )
        ).toList();
      }

      if (sortBy == 'Khoảng cách') {
        result.sort((a, b) => a.distance.compareTo(b.distance));
      } else if (sortBy == 'Đánh giá') {
        result.sort((a, b) => b.rating.compareTo(a.rating));
      }
    }
    return result;
  }

  Future<RestaurantModel> getRestaurantDetails(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _restaurants.firstWhere((r) => r.id == id, orElse: () => _restaurants.first);
  }

  Future<List<MenuModel>> getMenu(String restaurantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _menus[restaurantId] ?? _menus['1']!;
  }
}

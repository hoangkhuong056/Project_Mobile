# Hướng Dẫn Tích Hợp Supabase Vào Flutter (Gourmet App)

Để thay thế `MockApiService` thành dữ liệu thật từ Supabase, bạn cần làm theo các bước sau:

## 1. Cài đặt Package Supabase
Mở Terminal tại thư mục `Project_Mobile` và chạy lệnh:
```bash
flutter pub add supabase_flutter
```
*(Lưu ý: Nếu gặp lỗi symlinks trên Windows, hãy chạy lệnh này qua CMD Administrator hoặc Bật **Developer Mode** trong cài đặt Windows)*

## 2. Khởi tạo Supabase trong `main.dart`
Cập nhật file `lib/main.dart`:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );

  runApp(const MyApp());
}
```

## 3. Tạo Bảng (Tables) Trên Supabase
Truy cập vào [Supabase Dashboard](https://supabase.com/), chạy các mã SQL sau ở phần **SQL Editor** để tạo Data Schema cho ứng dụng 3 bảng: `restaurants`, `menus`, và `bookings`.

```sql
-- Tạo bảng restaurants
CREATE TABLE restaurants (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  name text NOT NULL,
  rating float DEFAULT 0.0,
  address text NOT NULL,
  distance float,
  category text[] DEFAULT '{}',
  thumbnails text[] DEFAULT '{}',
  tags text[] DEFAULT '{}',
  amenities text[] DEFAULT '{}'
);

-- Tạo bảng menus
CREATE TABLE menus (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  restaurant_id uuid REFERENCES restaurants(id) ON DELETE CASCADE,
  category_name text NOT NULL,
  name text NOT NULL,
  description text,
  price numeric NOT NULL,
  image_url text
);

-- Tạo bảng bookings
CREATE TABLE bookings (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  restaurant_id uuid REFERENCES restaurants(id) ON DELETE CASCADE,
  user_id uuid REFERENCES auth.users(id),
  date text NOT NULL,
  time_slot text NOT NULL,
  table_type text NOT NULL,
  guest_count integer DEFAULT 1,
  note text
);
```

## 4. Viết lại `SupabaseApiService`
Tạo file `lib/services/supabase_service.dart` kế thừa từ `ApiService`:

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/restaurant_model.dart';
import '../models/menu_model.dart';
import '../models/booking_model.dart';
import 'api_service.dart';

class SupabaseApiService implements ApiService {
  final supabase = Supabase.instance.client;

  @override
  Future<List<RestaurantModel>> getRestaurants({String? query, List<String>? filters}) async {
    final response = await supabase.from('restaurants').select();
    return (response as List).map((e) => RestaurantModel.fromJson(e)).toList();
  }

  @override
  Future<RestaurantModel> getRestaurantDetails(String id) async {
    final response = await supabase.from('restaurants').select().eq('id', id).single();
    return RestaurantModel.fromJson(response);
  }

  @override
  Future<List<MenuModel>> getMenu(String restaurantId) async {
    final response = await supabase.from('menus').select().eq('restaurant_id', restaurantId);
    
    // Logic gộp items theo category_name tương tự MenuModel...
    // Xử lý Map dữ liệu ở đây
    return []; // Trả về dạng List<MenuModel>
  }

  @override
  Future<bool> createBooking(BookingModel booking) async {
    try {
      await supabase.from('bookings').insert(booking.toJson());
      return true;
    } catch (e) {
      return false;
    }
  }
}
```

## 5. Sử Dụng trong UI
Thay vì khởi tạo `final ApiService _apiService = MockApiService();` ở các màn hình, hãy đổi thành:
`final ApiService _apiService = SupabaseApiService();`
Hoặc sử dụng `Provider` để nhúng vào toàn bộ App.

Xong! Bạn đã có một ứng dụng kết nối thời gian thực với CSDL.

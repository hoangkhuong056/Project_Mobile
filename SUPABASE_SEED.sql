-- =====================================================================
-- SUPABASE SEED DATA - Restaurant Booking App (Quy Nhon)
-- Chạy toàn bộ file này trong Supabase SQL Editor
-- =====================================================================

-- ─── 1. TẠO / CẬP NHẬT BẢNG restaurants ────────────────────────────
CREATE TABLE IF NOT EXISTS restaurants (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  rating FLOAT DEFAULT 0.0,
  review_count INT DEFAULT 0,
  address TEXT NOT NULL,
  distance FLOAT DEFAULT 0.0,
  price_range TEXT DEFAULT '$$',
  category TEXT[] DEFAULT '{}',
  thumbnails TEXT[] DEFAULT '{}',
  tags TEXT[] DEFAULT '{}',
  amenities TEXT[] DEFAULT '{}',
  description TEXT DEFAULT '',
  open_hours TEXT DEFAULT '08:00 - 22:00',
  phone TEXT DEFAULT '',
  is_promoted BOOLEAN DEFAULT FALSE,
  promo_label TEXT
);

-- ─── 2. TẠO BẢNG menu_items ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS menu_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  restaurant_id TEXT REFERENCES restaurants(id) ON DELETE CASCADE,
  category_name TEXT NOT NULL,
  name TEXT NOT NULL,
  description TEXT DEFAULT '',
  price NUMERIC NOT NULL,
  image_url TEXT
);

-- ─── 3. TẠO BẢNG bookings ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  restaurant_id TEXT NOT NULL,
  user_id UUID REFERENCES auth.users(id),
  date TEXT NOT NULL,
  time_slot TEXT NOT NULL,
  table_type TEXT NOT NULL,
  guest_count INT DEFAULT 1,
  note TEXT DEFAULT '',
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ─── 4. TẠO BẢNG profiles ───────────────────────────────────────────
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT,
  phone TEXT,
  avatar_url TEXT,
  restaurant_id TEXT REFERENCES restaurants(id),
  role TEXT DEFAULT 'user'
);

-- Tự động tạo profile khi user đăng ký
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', 'Người dùng'),
    NULL,
    'user'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- ─── 5. TẠO BẢNG favorites ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  restaurant_id TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, restaurant_id)
);

-- ─── 6. TẠO BẢNG reviews ────────────────────────────────────────────
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  restaurant_id TEXT NOT NULL,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating FLOAT NOT NULL,
  comment TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ─── 7. SEED DỮ LIỆU MẪU restaurants ───────────────────────────────
-- Lưu ý: KHÔNG DELETE restaurants ở đây vì có thể đang bị bookings tham chiếu (FK).
-- Dùng UPSERT để cập nhật/đồng bộ dữ liệu seed mà không phá FK.
INSERT INTO restaurants (id, name, rating, review_count, address, distance, price_range, category, thumbnails, tags, amenities, description, open_hours, phone, is_promoted, promo_label) VALUES
(
  '1',
  'Surf Bar Quy Nhơn',
  4.8,
  128,
  '21 Xuân Diệu, Tp. Quy Nhơn, Bình Định',
  0.3,
  '$$$',
  ARRAY['Bar/Pub','Hải Sản'],
  ARRAY['https://th.bing.com/th/id/R.986cbfa24d228002db369270317e323d?rik=%2fqp5ZF4MrJrnLw&pid=ImgRaw&r=0'],
  ARRAY['View biển','Cocktail','Bar/Pub'],
  ARRAY['WiFi miễn phí','Bar','Âm nhạc sống','Không gian ngoài trời','Bãi đỗ xe'],
  'Surf Bar tọa lạc ngay bên bờ biển Quy Nhơn thơ mộng. Nơi đây phục vụ các loại cocktail thủ công và đồ ăn hải sản tươi ngon, không khí lãng mạn tuyệt vời cho các buổi tối bên bạn bè hoặc người thân.',
  '14:00 - 24:00',
  '0256 3821 234',
  TRUE,
  'Hot spot #1'
),
(
  '2',
  'Cơm Gà Bà Luận',
  4.6,
  245,
  '155 Hai Bà Trưng, Tp. Quy Nhơn',
  0.8,
  '$',
  ARRAY['Đặc Sản','Bình Dân'],
  ARRAY['https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=800', 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800'],
  ARRAY['Đặc sản địa phương','Bình dân','Trưa'],
  ARRAY['Điều hoà','Chỗ đỗ xe','Mang về'],
  'Quán cơm gà nổi tiếng nhất Quy Nhơn với hơn 30 năm truyền thống. Cơm gà thơm ngon, gà ta mềm ngọt, nước dùng đậm đà đặc trưng của người miền Trung.',
  '06:00 - 14:00',
  '0256 3822 567',
  FALSE,
  NULL
),
(
  '3',
  'Nhà Hàng Ánh Hồng',
  4.7,
  189,
  '55 Nguyễn Huệ, Tp. Quy Nhơn',
  1.2,
  '$$$',
  ARRAY['Sang Trọng','Hải Sản'],
  ARRAY['https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800', 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=800'],
  ARRAY['Hải sản','Sang Trọng','View biển'],
  ARRAY['WiFi miễn phí','Điều hoà','Tầm nhìn biển','Phòng VIP','Chỗ đỗ xe','Nhạc sống cuối tuần'],
  'Nhà hàng hải sản cao cấp với tầm nhìn ra biển tuyệt đẹp. Chuyên phục vụ hải sản tươi sống được đánh bắt hàng ngày, cùng các món ăn đặc sản miền Trung được chế biến tinh tế.',
  '10:00 - 22:00',
  '0256 3896 789',
  TRUE,
  'Giảm 15% cuối tuần'
),
(
  '4',
  'Quán Bún Chả Cá 109',
  4.5,
  312,
  '109 Mai Xuân Thưởng, Tp. Quy Nhơn',
  0.5,
  '$',
  ARRAY['Đặc Sản','Ăn Sáng','Bình Dân'],
  ARRAY['https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=800'],
  ARRAY['Bún chả cá','Đặc sản','Sáng','Bình dân'],
  ARRAY['Điều hoà','Mang về'],
  'Quán bún chả cá lừng danh tại Quy Nhơn. Nước dùng cá ngọt thanh, chả cá thơm dai, rau sống phong phú. Mở cửa sáng sớm phục vụ bữa sáng cho dân địa phương và du khách.',
  '05:30 - 11:00',
  '0905 456 789',
  FALSE,
  NULL
),
(
  '5',
  'Beach Club FLC',
  4.9,
  87,
  'Khu nghỉ dưỡng FLC, Tp. Quy Nhơn',
  5.2,
  '$$$',
  ARRAY['Bar/Pub','Sang Trọng'],
  ARRAY['https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?w=800', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800'],
  ARRAY['View biển','Hồ bơi','Sang Trọng','Cocktail'],
  ARRAY['WiFi miễn phí','Hồ bơi','Spa','Bãi đỗ xe rộng','Nhạc DJ','Buffet'],
  'Beach Club sang trọng nằm trong khu nghỉ dưỡng FLC Quy Nhơn 5 sao. Trải nghiệm ẩm thực cao cấp kết hợp với hoạt động giải trí bên bờ biển thơ mộng nhất miền Trung.',
  '08:00 - 23:00',
  '0256 3898 100',
  TRUE,
  'Premium Club ⭐'
),
(
  '6',
  'Chợ Đêm Ẩm Thực Quy Nhơn',
  4.3,
  567,
  'Đường Bạch Đằng, Tp. Quy Nhơn',
  0.9,
  '$',
  ARRAY['Bình Dân','Đặc Sản','Ăn Sáng'],
  ARRAY['https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800'],
  ARRAY['Bình dân','Chợ đêm','Đặc sản'],
  ARRAY['Không gian ngoài trời','Nhiều gian hàng'],
  'Khu ẩm thực chợ đêm sôi động nhất Quy Nhơn. Tập hợp hàng chục gian hàng phục vụ đủ loại món ăn đặc sản địa phương như nem chả, bánh xèo, bún sứa, ram cuốn... Không khí nhộn nhịp và vui vẻ.',
  '17:00 - 23:00',
  '0905 111 222',
  FALSE,
  NULL
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  rating = EXCLUDED.rating,
  review_count = EXCLUDED.review_count,
  address = EXCLUDED.address,
  distance = EXCLUDED.distance,
  price_range = EXCLUDED.price_range,
  category = EXCLUDED.category,
  thumbnails = EXCLUDED.thumbnails,
  tags = EXCLUDED.tags,
  amenities = EXCLUDED.amenities,
  description = EXCLUDED.description,
  open_hours = EXCLUDED.open_hours,
  phone = EXCLUDED.phone,
  is_promoted = EXCLUDED.is_promoted,
  promo_label = EXCLUDED.promo_label;

-- ─── 8. SEED DỮ LIỆU menu_items ─────────────────────────────────────
-- Xóa menu cũ của các nhà hàng seed để tránh bị duplicate khi chạy lại seed.
DELETE FROM menu_items WHERE restaurant_id IN ('1','2','3','4','5','6');

INSERT INTO menu_items (restaurant_id, category_name, name, description, price, image_url) VALUES
-- Surf Bar
('1', 'Đồ uống', 'Mojito Truyền Thống', 'Cocktail với chanh tươi, bạc hà và rum', 85000, 'https://images.unsplash.com/photo-1551538827-9c037cb4f32a?w=400'),
('1', 'Đồ uống', 'Piña Colada', 'Cocktail dứa và dừa nhiệt đới', 90000, 'https://images.unsplash.com/photo-1587223075055-82e9a937ddff?w=400'),
('1', 'Đồ uống', 'Blue Lagoon', 'Cocktail màu xanh biển đẹp mắt', 80000, 'https://images.unsplash.com/photo-1514362545857-3bc16c4c7d1b?w=400'),
('1', 'Khai Vị', 'Hải Sản Nướng Tảng', 'Tôm, mực, nghêu nướng muối ớt', 180000, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'),
('1', 'Khai Vị', 'Gỏi Sứa Biển', 'Sứa tươi với rau thơm và đặc sản biển', 95000, NULL),
('1', 'Món Chính', 'Tôm Hùm Nướng', 'Tôm hùm Bình Định nướng bơ tỏi', 450000, 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=400'),

-- Cơm Gà
('2', 'Cơm', 'Cơm Gà Đặc Biệt', 'Cơm trắng + gà ta + nước dùng đặc trưng', 55000, 'https://images.unsplash.com/photo-1569050467447-ce54b3bbc37d?w=400'),
('2', 'Cơm', 'Cơm Gà Thường', 'Suất cơm gà tiêu chuẩn', 40000, NULL),
('2', 'Đồ uống', 'Nước Cốt Chanh', 'Chanh tươi mát lạnh', 15000, NULL),
('2', 'Đồ uống', 'Trà Đá', 'Trà xanh ướp lạnh', 5000, NULL),

-- Ánh Hồng
('3', 'Hải Sản', 'Tôm Sú Hấp Gừng', 'Tôm sú tươi hấp với gừng sả', 220000, 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=400'),
('3', 'Hải Sản', 'Cá Mú Hấp Sốt Hoisin', 'Cá mú tươi hấp với sốt đặc trưng', 350000, NULL),
('3', 'Hải Sản', 'Ghẹ Rang Me', 'Ghẹ biển rang với me và ớt', 280000, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'),
('3', 'Khai Vị', 'Gỏi Cuốn Tôm', 'Gỏi cuốn tươi với tôm nướng', 75000, NULL),
('3', 'Tráng Miệng', 'Chè Ba Màu', 'Chè 3 vị đặc trưng miền Trung', 35000, NULL),

-- Bún Chả Cá
('4', 'Bún', 'Bún Chả Cá Đặc Biệt', 'Bún với chả cá đặc biệt và nhiều topping', 45000, NULL),
('4', 'Bún', 'Bún Chả Cá Thường', 'Bún chả cá kinh điển', 30000, NULL),
('4', 'Đồ uống', 'Cà Phê Sữa Đá', 'Cà phê phin truyền thống', 20000, NULL);

-- ─── 9. BẬT ROW LEVEL SECURITY (RLS) ─────────────────────────────────
ALTER TABLE restaurants ENABLE ROW LEVEL SECURITY;
ALTER TABLE menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

-- Public đọc được restaurants và menu_items
DROP POLICY IF EXISTS "Public restaurants read" ON restaurants;
CREATE POLICY "Public restaurants read" ON restaurants FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public menu read" ON menu_items;
CREATE POLICY "Public menu read" ON menu_items FOR SELECT USING (true);

-- Owner (auth user) có thể manage menu_items
DROP POLICY IF EXISTS "Owner manage menu" ON menu_items;
CREATE POLICY "Owner manage menu" ON menu_items FOR ALL USING (auth.role() = 'authenticated');

-- INSERT cần WITH CHECK (nếu không sẽ bị chặn khi RLS bật)
DROP POLICY IF EXISTS "Owner insert menu" ON menu_items;
CREATE POLICY "Owner insert menu" ON menu_items
FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Bookings: user tự quản lý
DROP POLICY IF EXISTS "User own bookings" ON bookings;
CREATE POLICY "User own bookings" ON bookings FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Owner read all bookings" ON bookings;
CREATE POLICY "Owner read all bookings" ON bookings FOR SELECT USING (auth.role() = 'authenticated');

-- Profiles: user đọc/sửa profile của mình
DROP POLICY IF EXISTS "User own profile" ON profiles;
CREATE POLICY "User own profile" ON profiles FOR ALL USING (auth.uid() = id);

DROP POLICY IF EXISTS "Public profiles read" ON profiles;
CREATE POLICY "Public profiles read" ON profiles FOR SELECT USING (true);

-- Favorites: user tự quản lý
DROP POLICY IF EXISTS "User own favorites" ON favorites;
CREATE POLICY "User own favorites" ON favorites FOR ALL USING (auth.uid() = user_id);

-- Reviews: public đọc, user auth ghi
DROP POLICY IF EXISTS "Public reviews read" ON reviews;
CREATE POLICY "Public reviews read" ON reviews FOR SELECT USING (true);

DROP POLICY IF EXISTS "Auth users write reviews" ON reviews;
CREATE POLICY "Auth users write reviews" ON reviews FOR INSERT WITH CHECK (auth.role() = 'authenticated');

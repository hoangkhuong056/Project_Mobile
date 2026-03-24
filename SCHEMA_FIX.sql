-- =====================================================================
-- SUPABASE SCHEMA FIX - Fix Critical FK & Policy Issues
-- Chạy SAU SUPABASE_SEED.sql trong Supabase SQL Editor
-- =====================================================================

-- ─── 1. Thêm FK constraint cho bookings.restaurant_id ─────────────────
-- Trước tiên xóa bookings cũ có restaurant_id không tồn tại
DELETE FROM bookings WHERE restaurant_id NOT IN (SELECT id FROM restaurants);

-- Thêm FK với CASCADE (xóa restaurant → xóa luôn bookings)
ALTER TABLE bookings
  DROP CONSTRAINT IF EXISTS bookings_restaurant_id_fkey,
  ADD CONSTRAINT bookings_restaurant_id_fkey
  FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
  ON DELETE CASCADE;

-- ─── 2. Thêm FK constraint cho reviews.restaurant_id ───────────────────
DELETE FROM reviews WHERE restaurant_id NOT IN (SELECT id FROM restaurants);

ALTER TABLE reviews
  DROP CONSTRAINT IF EXISTS reviews_restaurant_id_fkey,
  ADD CONSTRAINT reviews_restaurant_id_fkey
  FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
  ON DELETE CASCADE;

-- ─── 3. Sửa reviews.user_id FK → trỏ đúng auth.users ─────────────────
-- Xóa review orphan (user không còn trong profiles)
DELETE FROM reviews WHERE user_id NOT IN (SELECT id FROM profiles);

ALTER TABLE reviews
  DROP CONSTRAINT IF EXISTS reviews_user_id_fkey,
  ADD CONSTRAINT reviews_user_id_fkey
  FOREIGN KEY (user_id) REFERENCES profiles(id)
  ON DELETE CASCADE;

-- ─── 4. Thêm FK constraint cho favorites.restaurant_id ────────────────
DELETE FROM favorites WHERE restaurant_id NOT IN (SELECT id FROM restaurants);

ALTER TABLE favorites
  DROP CONSTRAINT IF EXISTS favorites_restaurant_id_fkey,
  ADD CONSTRAINT favorites_restaurant_id_fkey
  FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
  ON DELETE CASCADE;

-- ─── 5. Thêm ON DELETE cho bookings.user_id ──────────────────────────
ALTER TABLE bookings
  DROP CONSTRAINT IF EXISTS bookings_user_id_fkey,
  ADD CONSTRAINT bookings_user_id_fkey
  FOREIGN KEY (user_id) REFERENCES auth.users(id)
  ON DELETE SET NULL;

-- ─── 6. Thêm ON DELETE cho profiles.restaurant_id ────────────────────
ALTER TABLE profiles
  DROP CONSTRAINT IF EXISTS profiles_restaurant_id_fkey,
  ADD CONSTRAINT profiles_restaurant_id_fkey
  FOREIGN KEY (restaurant_id) REFERENCES restaurants(id)
  ON DELETE SET NULL;

-- ─── 7. Thêm INDEX cho FK columns (tăng performance) ─────────────────
CREATE INDEX IF NOT EXISTS idx_bookings_restaurant_id ON bookings(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_bookings_user_id ON bookings(user_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings(date);
CREATE INDEX IF NOT EXISTS idx_menu_items_restaurant_id ON menu_items(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_reviews_restaurant_id ON reviews(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_reviews_user_id ON reviews(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_restaurant_id ON favorites(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_profiles_restaurant_id ON profiles(restaurant_id);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);

-- ─── 8. Xóa duplicate/conflicting RLS policies ──────────────────────

-- bookings: gộp thành 1 policy duy nhất
DROP POLICY IF EXISTS "User own bookings" ON bookings;
DROP POLICY IF EXISTS "Owner read all bookings" ON bookings;
DROP POLICY IF EXISTS "Owner manage restaurant bookings" ON bookings;

CREATE POLICY "Bookings access policy" ON bookings
  FOR ALL USING (
    auth.uid() = user_id
    OR (
      SELECT restaurant_id FROM profiles
      WHERE id = auth.uid() AND role = 'owner'
    ) = restaurant_id
  );

-- menu_items: gộp thành 1 policy duy nhất
DROP POLICY IF EXISTS "Owner manage menu" ON menu_items;
DROP POLICY IF EXISTS "Owner insert menu" ON menu_items;
DROP POLICY IF EXISTS "Owner manage own menu" ON menu_items;

CREATE POLICY "Menu items access policy" ON menu_items
  FOR ALL USING (
    auth.uid() = (
      SELECT p.id FROM profiles p
      JOIN restaurants r ON r.id = p.restaurant_id
      WHERE r.id = menu_items.restaurant_id AND p.role = 'owner'
    )
    OR EXISTS (SELECT 1 FROM restaurants WHERE id = menu_items.restaurant_id)
  );

-- ─── 9. Thêm cột updated_at cho bookings, reviews, favorites ──────────
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE reviews ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE favorites ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE restaurants ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- Trigger auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_bookings_updated_at ON bookings;
CREATE TRIGGER update_bookings_updated_at
  BEFORE UPDATE ON bookings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_reviews_updated_at ON reviews;
CREATE TRIGGER update_reviews_updated_at
  BEFORE UPDATE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_favorites_updated_at ON favorites;
CREATE TRIGGER update_favorites_updated_at
  BEFORE UPDATE ON favorites
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_restaurants_updated_at ON restaurants;
CREATE TRIGGER update_restaurants_updated_at
  BEFORE UPDATE ON restaurants
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ─── 10. Seed thêm menu cho Beach Club FLC và Chợ Đêm ────────────────
DELETE FROM menu_items WHERE restaurant_id IN ('5', '6');

INSERT INTO menu_items (restaurant_id, category_name, name, description, price, image_url) VALUES
-- Beach Club FLC
('5', 'Cocktail', 'Sunset Mojito', 'Mojito với hoa atiso và rum phong cách Pháp', 120000, 'https://images.unsplash.com/photo-1551538827-9c037cb4f32a?w=400'),
('5', 'Cocktail', 'Tropical Paradise', 'Pina Colada đặc biệt với dứa tươi và coconut cream', 135000, 'https://images.unsplash.com/photo-1587223075055-82e9a937ddff?w=400'),
('5', 'Cocktail', 'Ocean Breeze', 'Vodka với nho và bạc hà', 110000, NULL),
('5', 'Khai Vị', 'Bruschetta Ý', 'Bánh mì nướng với cà chua, tỏi và basil', 95000, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'),
('5', 'Món Chính', 'Beef Steak Premium', 'Thịt bò Mỹ 200g sốt tiêu đen', 450000, 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=400'),
('5', 'Món Chính', 'Grilled Salmon', 'Cá hồi Na Uy nướng với rau củ', 380000, NULL),
('5', 'Tráng Miệng', 'Tiramisu Ý', 'Bánh tiramisu nguyên bản', 85000, NULL),
('5', 'Combo', 'Couple Set', 'Set 2 người: 2 cocktail + 1 món chính + 1 tráng miệng', 850000, NULL),

-- Chợ Đêm Ẩm Thực
('6', 'Đặc sản', 'Bánh Xèo Miền Trung', 'Bánh xèo giòn rụm với tôm và thịt', 35000, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400'),
('6', 'Đặc sản', 'Nem Chả Nướng', 'Nem chả Quy Nhơn nướng than hoa', 40000, NULL),
('6', 'Đặc sản', 'Bún Sứa Chấm Gỏi', 'Bún sứa Quy Nhơn đặc trưng', 45000, NULL),
('6', 'Đặc sản', 'Ram Cuốn', 'Ram cuốn giòn tan với tôm thịt', 30000, NULL),
('6', 'Đồ uống', 'Sữa Đậu Nành', 'Sữa đậu nành nóng hổi', 15000, NULL),
('6', 'Đồ uống', 'Sinh Tố Bơ', 'Sinh tố bơ béo ngậy', 25000, NULL),
('6', 'Tráng Miệng', 'Chè Khúc Bạch', 'Chè khúc bạch thanh mát', 20000, NULL);

-- ─── 11. Seed thêm review mẫu cho restaurants ────────────────────────
DO $$
DECLARE
  -- Lấy một user_id làm reviewer (hoặc tạo user test)
  sample_uid UUID;
BEGIN
  -- Tìm user đầu tiên làm reviewer mẫu
  SELECT id INTO sample_uid FROM auth.users LIMIT 1;

  IF sample_uid IS NOT NULL THEN
    INSERT INTO reviews (restaurant_id, user_id, rating, comment) VALUES
      ('1', sample_uid, 5.0, 'Quán đẹp, view biển tuyệt vời! Cocktail ngon, nhân viên thân thiện. Chắc chắn sẽ quay lại! 🌊'),
      ('1', sample_uid, 4.5, 'Không gian lãng mạn, phù hợp hẹn hò. Giá hơi cao nhưng xứng đáng.'),
      ('2', sample_uid, 5.0, 'Cơm gà ngon nhất Quy Nhơn! Gà mềm, nước dùng đậm đà. Quán đông nhưng nhanh. Giá rẻ!'),
      ('2', sample_uid, 4.0, 'Gà ngon thật, nhưng phải đến sớm không hết món. Mở sớm 6h rất tiện.'),
      ('3', sample_uid, 4.8, 'Hải sản tươi sống, chế biến ngon. View biển đẹp. Phù hợp tiệc tất niên.'),
      ('4', sample_uid, 4.5, 'Bún chả cá ngon, nước dùng ngọt thanh. Mở sớm 5h30 rất tiện cho người đi làm.'),
      ('5', sample_uid, 5.0, 'Trải nghiệm sang trọng bậc nhất Quy Nhơn. Cocktail premium, view FLC đỉnh!'),
      ('6', sample_uid, 4.2, 'Chợ đêm sôi động, nhiều món ngon. Giá bình dân. Nên đi vào cuối tuần.')
    ON CONFLICT DO NOTHING;
  END IF;
END $$;

-- ─── 12. Kiểm tra tổng quát ───────────────────────────────────────────
SELECT '=== TABLE ROW COUNTS ===' AS status;
SELECT 'restaurants' AS tbl, COUNT(*) AS count FROM restaurants
UNION ALL SELECT 'menu_items', COUNT(*) FROM menu_items
UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL SELECT 'profiles', COUNT(*) FROM profiles
UNION ALL SELECT 'favorites', COUNT(*) FROM favorites
UNION ALL SELECT 'reviews', COUNT(*) FROM reviews;

SELECT '=== FOREIGN KEY CONSTRAINTS ===' AS status;
SELECT conname, contype,
  conrelid::regclass AS from_table,
  confrelid::regclass AS to_table
FROM pg_constraint
WHERE conrelid IN (
  'bookings'::regclass, 'reviews'::regclass, 'favorites'::regclass,
  'profiles'::regclass, 'menu_items'::regclass
)
ORDER BY conrelid::regclass::text;

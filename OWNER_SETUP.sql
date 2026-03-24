-- =====================================================================
-- OWNER AUTO SEED SQL - Tạo tự động 6 owner cho 6 nhà hàng
-- Chạy toàn bộ file này trong Supabase SQL Editor
-- =====================================================================

-- ─── BƯỚC 1: Thêm cột restaurant_id vào profiles (nếu chưa có) ───────
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS restaurant_id TEXT;

-- ─── BƯỚC 2: Xoá owner cũ nếu cần chạy lại (tránh duplicate) ─────────
DELETE FROM auth.users WHERE email IN (
  'owner.surfbar@quynhon.vn',
  'owner.comga@quynhon.vn',
  'owner.anhhong@quynhon.vn',
  'owner.bunchaca@quynhon.vn',
  'owner.flcbeach@quynhon.vn',
  'owner.chodem@quynhon.vn'
);

-- ─── BƯỚC 3: Tạo biến lưu UUID cho từng owner ────────────────────────
DO $$
DECLARE
  uid1 UUID := gen_random_uuid();
  uid2 UUID := gen_random_uuid();
  uid3 UUID := gen_random_uuid();
  uid4 UUID := gen_random_uuid();
  uid5 UUID := gen_random_uuid();
  uid6 UUID := gen_random_uuid();
BEGIN

  -- ═══ INSERT vào auth.users ══════════════════════════════════════════
  INSERT INTO auth.users (
    instance_id, id, aud, role, email,
    encrypted_password, email_confirmed_at,
    last_sign_in_at, raw_app_meta_data, raw_user_meta_data,
    created_at, updated_at,
    confirmation_token, email_change, email_change_token_new, recovery_token
  ) VALUES
  -- Owner 1: Surf Bar Quy Nhơn
  (
    '00000000-0000-0000-0000-000000000000', uid1, 'authenticated', 'authenticated',
    'owner.surfbar@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Surf Bar Quy Nhơn","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  ),
  -- Owner 2: Cơm Gà Bà Luận
  (
    '00000000-0000-0000-0000-000000000000', uid2, 'authenticated', 'authenticated',
    'owner.comga@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Cơm Gà Bà Luận","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  ),
  -- Owner 3: Nhà Hàng Ánh Hồng
  (
    '00000000-0000-0000-0000-000000000000', uid3, 'authenticated', 'authenticated',
    'owner.anhhong@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Nhà Hàng Ánh Hồng","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  ),
  -- Owner 4: Quán Bún Chả Cá 109
  (
    '00000000-0000-0000-0000-000000000000', uid4, 'authenticated', 'authenticated',
    'owner.bunchaca@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Quán Bún Chả Cá 109","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  ),
  -- Owner 5: Beach Club FLC
  (
    '00000000-0000-0000-0000-000000000000', uid5, 'authenticated', 'authenticated',
    'owner.flcbeach@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Beach Club FLC","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  ),
  -- Owner 6: Chợ Đêm Ẩm Thực
  (
    '00000000-0000-0000-0000-000000000000', uid6, 'authenticated', 'authenticated',
    'owner.chodem@quynhon.vn',
    crypt('Owner@123', gen_salt('bf')),
    NOW(), NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"full_name":"Chủ Chợ Đêm Ẩm Thực","role":"owner"}',
    NOW(), NOW(), '', '', '', ''
  );

  -- ═══ INSERT vào auth.identities ═════════════════════════════════════
  INSERT INTO auth.identities (
    id, provider_id, user_id, identity_data, provider,
    last_sign_in_at, created_at, updated_at
  ) VALUES
  (gen_random_uuid(), uid1::text, uid1, json_build_object('sub', uid1::text, 'email', 'owner.surfbar@quynhon.vn'), 'email', NOW(), NOW(), NOW()),
  (gen_random_uuid(), uid2::text, uid2, json_build_object('sub', uid2::text, 'email', 'owner.comga@quynhon.vn'), 'email', NOW(), NOW(), NOW()),
  (gen_random_uuid(), uid3::text, uid3, json_build_object('sub', uid3::text, 'email', 'owner.anhhong@quynhon.vn'), 'email', NOW(), NOW(), NOW()),
  (gen_random_uuid(), uid4::text, uid4, json_build_object('sub', uid4::text, 'email', 'owner.bunchaca@quynhon.vn'), 'email', NOW(), NOW(), NOW()),
  (gen_random_uuid(), uid5::text, uid5, json_build_object('sub', uid5::text, 'email', 'owner.flcbeach@quynhon.vn'), 'email', NOW(), NOW(), NOW()),
  (gen_random_uuid(), uid6::text, uid6, json_build_object('sub', uid6::text, 'email', 'owner.chodem@quynhon.vn'), 'email', NOW(), NOW(), NOW());

  -- ═══ INSERT vào profiles ════════════════════════════════════════════
  INSERT INTO profiles (id, full_name, role, restaurant_id) VALUES
  (uid1, 'Chủ Surf Bar Quy Nhơn',      'owner', '1'),
  (uid2, 'Chủ Cơm Gà Bà Luận',         'owner', '2'),
  (uid3, 'Chủ Nhà Hàng Ánh Hồng',      'owner', '3'),
  (uid4, 'Chủ Quán Bún Chả Cá 109',    'owner', '4'),
  (uid5, 'Chủ Beach Club FLC',          'owner', '5'),
  (uid6, 'Chủ Chợ Đêm Ẩm Thực',        'owner', '6')
  ON CONFLICT (id) DO UPDATE
    SET role = EXCLUDED.role,
        restaurant_id = EXCLUDED.restaurant_id,
        full_name = EXCLUDED.full_name;

END $$;

-- ─── BƯỚC 4: Cập nhật RLS policies ───────────────────────────────────

-- Cho phép owner đọc/sửa booking nhà hàng của mình
DROP POLICY IF EXISTS "Owner manage restaurant bookings" ON bookings;
CREATE POLICY "Owner manage restaurant bookings" ON bookings
  FOR ALL USING (
    auth.uid() = user_id
    OR restaurant_id = (
      SELECT restaurant_id FROM profiles
      WHERE id = auth.uid() AND role = 'owner'
    )
  );

-- Cho phép owner sửa menu nhà hàng của mình
DROP POLICY IF EXISTS "Owner manage own menu" ON menu_items;
CREATE POLICY "Owner manage own menu" ON menu_items
  FOR ALL USING (
    restaurant_id = (
      SELECT restaurant_id FROM profiles
      WHERE id = auth.uid() AND role = 'owner'
    )
    OR auth.role() = 'authenticated'
  );

-- ─── BƯỚC 5: Seed booking mẫu để test dashboard ──────────────────────
-- Lấy UUID của owner 1 (Surf Bar) và chèn booking mẫu
DO $$
DECLARE
  owner1_uid UUID;
  sample_user_uid UUID;
BEGIN
  -- Lấy uid của owner1 để tạo booking mẫu
  SELECT id INTO owner1_uid FROM auth.users WHERE email = 'owner.surfbar@quynhon.vn' LIMIT 1;
  -- Dùng chính owner làm user test booking (trong thực tế sẽ là customer)
  sample_user_uid := owner1_uid;

  IF owner1_uid IS NOT NULL THEN
    INSERT INTO bookings (restaurant_id, user_id, date, time_slot, table_type, guest_count, note, status, created_at)
    VALUES
      ('1', sample_user_uid, '2026-03-18', '19:00', 'Ngoài Trời', 4, 'Bàn góc nhìn ra biển', 'pending', NOW()),
      ('1', sample_user_uid, '2026-03-18', '20:30', 'Quầy Bar', 2, '', 'pending', NOW() - INTERVAL '5 minutes'),
      ('1', sample_user_uid, '2026-03-17', '18:00', 'Phòng VIP', 8, 'Tiệc sinh nhật, cần nến và hoa', 'confirmed', NOW() - INTERVAL '2 hours'),
      ('1', sample_user_uid, '2026-03-16', '19:30', 'Tiêu Chuẩn', 3, '', 'completed', NOW() - INTERVAL '1 day'),
      ('1', sample_user_uid, '2026-03-15', '20:00', 'Ngoài Trời', 6, '', 'cancelled', NOW() - INTERVAL '2 days')
    ON CONFLICT DO NOTHING;
  END IF;
END $$;

-- ─── KIỂM TRA KẾT QUẢ ────────────────────────────────────────────────
SELECT
  u.email,
  p.full_name,
  p.role,
  p.restaurant_id,
  r.name AS restaurant_name
FROM auth.users u
JOIN profiles p ON p.id = u.id
LEFT JOIN restaurants r ON r.id = p.restaurant_id
WHERE p.role = 'owner'
ORDER BY p.restaurant_id;

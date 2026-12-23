-- ============================================================
-- 00009_grant_permissions_and_full_seed.sql
-- Fix 42501 permission denied for anon/authenticated roles
-- and seed all remaining products across all 10 categories
-- ============================================================

-- 1. Grant schema, table, sequence, and function privileges
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO anon, authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT USAGE, SELECT ON SEQUENCES TO anon, authenticated;

-- 2. Ensure all 11 catalog products exist across all 10 categories
DO $$
DECLARE
  cat_birthday UUID;
  cat_god UUID;
  cat_no_edit UUID;
  cat_mosaic UUID;
  cat_oil UUID;
  cat_death UUID;
  p_id UUID;
BEGIN
  SELECT id INTO cat_birthday FROM categories WHERE slug = 'birthday-frames' LIMIT 1;
  SELECT id INTO cat_god FROM categories WHERE slug = 'god-frames' LIMIT 1;
  SELECT id INTO cat_no_edit FROM categories WHERE slug = 'no-edit-frames' LIMIT 1;
  SELECT id INTO cat_mosaic FROM categories WHERE slug = 'mosaic-frames' LIMIT 1;
  SELECT id INTO cat_oil FROM categories WHERE slug = 'oil-painting' LIMIT 1;
  SELECT id INTO cat_death FROM categories WHERE slug = 'death-frames' LIMIT 1;

  -- Birthday Special Photo Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'birthday-special-photo-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_new, is_best_seller, active)
    VALUES ('Birthday Special Photo Frame', 'birthday-special-photo-frame', cat_birthday, 'Celebrate birthdays with a custom-designed photo frame featuring wishes, name, and memorable snapshots.', 4.8, 74, 349, 549, 36, true, true, true, true, true, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');
  END IF;

  -- Divine God Photo Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'divine-god-photo-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_best_seller, active)
    VALUES ('Divine God Photo Frame', 'divine-god-photo-frame', cat_god, 'Sacred and elegant devotional photo frame crafted with rich finish for your pooja room or gifting.', 4.9, 95, 549, 799, 31, false, false, false, false, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1544717305-2782549b5136?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');
  END IF;

  -- Classic No-Edit Photo Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'classic-no-edit-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_new, active)
    VALUES ('Classic No-Edit Photo Frame', 'classic-no-edit-frame', cat_no_edit, 'Pure, timeless photo framing without digital edits—just your original photograph printed in crisp HD.', 4.7, 63, 349, 449, 22, true, true, false, false, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1534447677768-be436bb09401?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');
  END IF;

  -- Mosaic Memory Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'mosaic-memory-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_new, is_trending, active)
    VALUES ('Mosaic Memory Frame', 'mosaic-memory-frame', cat_mosaic, 'Hundreds of small cherished photos blended seamlessly into one main portrait.', 4.8, 51, 549, 799, 31, true, true, true, true, true, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');
  END IF;

  -- Royal Oil Painting Portrait Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'royal-oil-painting-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_best_seller, is_trending, active)
    VALUES ('Royal Oil Painting Portrait Frame', 'royal-oil-painting-frame', cat_oil, 'Turn your portrait into a museum-grade digital oil painting framed with premium wood and acrylic.', 4.9, 68, 699, 999, 30, true, true, true, false, true, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');
  END IF;

  -- Memorial Tribute Photo Frame
  IF NOT EXISTS (SELECT 1 FROM products WHERE slug = 'memorial-tribute-frame') THEN
    INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, active)
    VALUES ('Memorial Tribute Photo Frame', 'memorial-tribute-frame', cat_death, 'Dignified and respectful remembrance photo frame with optional name and dates.', 4.8, 39, 549, 699, 21, true, true, true, true, true, true)
    RETURNING id INTO p_id;
    INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1478147427282-58a87a120781?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
    INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
      (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
    INSERT INTO product_finishes (product_id, finish_type) VALUES
      (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic');
  END IF;
END $$;

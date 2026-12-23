

-- ============================================================
-- 00001_initial_schema.sql
-- ============================================================

-- Initial Schema Migration for Vinayaka Frames

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Categories Table
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  image_url TEXT,
  cloudinary_public_id TEXT,
  active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Products Table
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
  description TEXT,
  rating DECIMAL(3,2) DEFAULT 0.00,
  reviews_count INTEGER DEFAULT 0,
  price DECIMAL(10,2) NOT NULL,
  original_price DECIMAL(10,2),
  discount INTEGER,
  customizable BOOLEAN DEFAULT false,
  photo_upload BOOLEAN DEFAULT false,
  custom_name BOOLEAN DEFAULT false,
  custom_message BOOLEAN DEFAULT false,
  stock BOOLEAN DEFAULT true,
  is_new BOOLEAN DEFAULT false,
  is_best_seller BOOLEAN DEFAULT false,
  is_trending BOOLEAN DEFAULT false,
  active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Product Images Table
CREATE TABLE product_images (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  cloudinary_public_id TEXT,
  is_main BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Product Sizes (For FRAME_SIZES and LED_FRAME_SIZES)
CREATE TABLE product_sizes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  size VARCHAR(100) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  is_led BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4b. Product Variants (Design Variants)
CREATE TABLE product_variants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  name VARCHAR(255) NOT NULL,
  image_url TEXT,
  price_adjustment DECIMAL(10,2) DEFAULT 0.00,
  active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Product Finishes
CREATE TABLE product_finishes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  finish_type VARCHAR(100) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 6. Reviews Table
CREATE TABLE reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  customer_name VARCHAR(255) NOT NULL,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5),
  content TEXT,
  approved BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 7. Site Settings Table (Key-Value or JSON store for global content)
CREATE TABLE site_settings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  setting_key VARCHAR(255) UNIQUE NOT NULL,
  setting_value JSONB NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert Default Site Settings
INSERT INTO site_settings (setting_key, setting_value) VALUES
('hero', '{"heading": "Capture Your Best Moments", "subtitle": "Premium quality personalized photo frames.", "button_text": "Shop Now", "hero_image": "", "hero_image_public_id": ""}'::jsonb),
('contact', '{"phone": "+91 93982 77441", "whatsapp": "919398277441", "email": "info@vinayakaframes.com", "address": "India"}'::jsonb),
('social', '{"instagram": "", "facebook": "", "youtube": ""}'::jsonb),
('footer', '{"text": "Vinayaka Frames - Quality You Can Trust", "copyright": "© 2026 Vinayaka Frames. All rights reserved."}'::jsonb),
('banner', '{"show": true, "text": "Free Shipping All Over India on Orders Above ₹999!"}'::jsonb);

-- Row Level Security (RLS) Policies

-- Enable RLS on all tables
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_sizes ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_variants ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_finishes ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE site_settings ENABLE ROW LEVEL SECURITY;

-- Allow public read access to all active content
CREATE POLICY "Allow public read-only access to categories" ON categories FOR SELECT USING (active = true);
CREATE POLICY "Allow public read-only access to products" ON products FOR SELECT USING (active = true);
CREATE POLICY "Allow public read-only access to product_images" ON product_images FOR SELECT USING (true);
CREATE POLICY "Allow public read-only access to product_sizes" ON product_sizes FOR SELECT USING (true);
CREATE POLICY "Allow public read-only access to product_variants" ON product_variants FOR SELECT USING (active = true);
CREATE POLICY "Allow public read-only access to product_finishes" ON product_finishes FOR SELECT USING (true);
CREATE POLICY "Allow public read-only access to approved reviews" ON reviews FOR SELECT USING (approved = true);
CREATE POLICY "Allow public read-only access to site_settings" ON site_settings FOR SELECT USING (true);

-- Allow authenticated admins to do everything (assuming admin user is authenticated via Supabase Auth)
CREATE POLICY "Allow authenticated users full access to categories" ON categories FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to products" ON products FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to product_images" ON product_images FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to product_sizes" ON product_sizes FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to product_finishes" ON product_finishes FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to reviews" ON reviews FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to site_settings" ON site_settings FOR ALL USING (auth.role() = 'authenticated');

-- Function to automatically update the 'updated_at' timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_site_settings_updated_at BEFORE UPDATE ON site_settings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();


-- ============================================================
-- 00002_seed_data.sql
-- ============================================================

-- Seed Data Migration for Vinayaka Frames
-- Run this in Supabase SQL Editor after 00001_initial_schema.sql

-- Insert Categories
INSERT INTO categories (name, slug, image_url, active) VALUES
('God Frames', 'god-frames', 'https://images.unsplash.com/photo-1544717305-2782549b5136?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('No-Edit Frames', 'no-edit-frames', 'https://images.unsplash.com/photo-1534447677768-be436bb09401?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Birthday Frames', 'birthday-frames', 'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Wedding Frames', 'wedding-frames', 'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Baby Frames', 'baby-frames', 'https://images.unsplash.com/photo-1519689680058-324335c77eba?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Death Frames', 'death-frames', 'https://images.unsplash.com/photo-1478147427282-58a87a120781?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Collage Frames', 'collage-frames', 'https://images.unsplash.com/photo-1507608158173-1dcec673a2e5?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Mosaic Frames', 'mosaic-frames', 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Oil Painting', 'oil-painting', 'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true),
('Personalized Gifts', 'personalized-gifts', 'https://images.unsplash.com/photo-1512909006721-3d6018887383?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60', true)
ON CONFLICT (slug) DO NOTHING;

-- Insert Products with Categories linked
DO $$
DECLARE
  cat_wedding UUID;
  cat_baby UUID;
  cat_gifts UUID;
  cat_collage UUID;
  cat_mosaic UUID;
  cat_god UUID;
  p_id UUID;
BEGIN
  SELECT id INTO cat_wedding FROM categories WHERE slug = 'wedding-frames' LIMIT 1;
  SELECT id INTO cat_baby FROM categories WHERE slug = 'baby-frames' LIMIT 1;
  SELECT id INTO cat_gifts FROM categories WHERE slug = 'personalized-gifts' LIMIT 1;
  SELECT id INTO cat_collage FROM categories WHERE slug = 'collage-frames' LIMIT 1;
  SELECT id INTO cat_mosaic FROM categories WHERE slug = 'mosaic-frames' LIMIT 1;
  SELECT id INTO cat_god FROM categories WHERE slug = 'god-frames' LIMIT 1;

  -- Product 1: Personalized Couple Frame
  INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, customizable, photo_upload, custom_name, custom_message, stock, is_best_seller, is_trending, active)
  VALUES ('Personalized Couple Frame', 'personalized-couple-frame', cat_wedding, 'A beautiful personalized frame to celebrate your love story. Perfect for weddings, anniversaries, or just to say "I love you". Comes with FREE gift packing.', 4.8, 124, 349, true, true, true, true, true, true, true, true)
  ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
  RETURNING id INTO p_id;

  INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
  INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
    (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
  INSERT INTO product_finishes (product_id, finish_type) VALUES
    (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');

  -- Product 2: Baby Birth Frame
  INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, customizable, photo_upload, custom_name, custom_message, stock, is_best_seller, active)
  VALUES ('Personalized Baby Birth Frame', 'personalized-baby-birth-frame', cat_baby, 'Capture the precious details of your little one''s arrival with this adorable birth details frame.', 4.9, 86, 349, true, true, true, true, true, true, true)
  ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
  RETURNING id INTO p_id;

  INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1519689680058-324335c77eba?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
  INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
    (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
  INSERT INTO product_finishes (product_id, finish_type) VALUES
    (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');

  -- Product 3: LED Heart Lamp
  INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_best_seller, is_trending, active)
  VALUES ('LED Heart Lamp', 'led-heart-lamp', cat_gifts, 'A glowing LED lamp in a beautiful heart shape. Personalize it with a special message.', 4.7, 42, 899, 1299, 30, true, true, false, true, true, true, true, true)
  ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
  RETURNING id INTO p_id;

  INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);

  -- Product 4: Custom Collage Frame
  INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, customizable, photo_upload, custom_name, custom_message, stock, is_new, active)
  VALUES ('Custom Collage Frame', 'custom-collage-frame', cat_collage, 'Combine up to 9 of your favorite memories in one stunning collage frame.', 4.6, 58, 349, true, true, false, false, true, true, true)
  ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
  RETURNING id INTO p_id;

  INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1507608158173-1dcec673a2e5?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);
  INSERT INTO product_sizes (product_id, size, price, is_led) VALUES
    (p_id, '8 × 12', 349, false), (p_id, '12 × 18', 549, false), (p_id, '16 × 24', 1299, false), (p_id, '20 × 30', 1699, false), (p_id, '24 × 36', 2449, false);
  INSERT INTO product_finishes (product_id, finish_type) VALUES
    (p_id, 'Glitter'), (p_id, 'Glossy'), (p_id, 'Matte'), (p_id, 'Fiber Glass / Acrylic'), (p_id, 'LED Lighting');

  -- Product 5: 3D Crystal Photo Cube
  INSERT INTO products (name, slug, category_id, description, rating, reviews_count, price, original_price, discount, customizable, photo_upload, custom_name, custom_message, stock, is_trending, active)
  VALUES ('3D Crystal Photo Cube', '3d-crystal-photo-cube', cat_gifts, 'Your 2D photo transformed into a mesmerizing 3D laser engraving inside a premium crystal cube.', 4.9, 112, 1099, 1499, 26, true, true, true, false, true, true, true)
  ON CONFLICT (slug) DO UPDATE SET name = EXCLUDED.name
  RETURNING id INTO p_id;

  INSERT INTO product_images (product_id, image_url, is_main) VALUES (p_id, 'https://images.unsplash.com/photo-1563241527-3004b7be0ffd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80', true);

END $$;

-- Insert Sample Reviews
INSERT INTO reviews (customer_name, rating, content, approved) VALUES
('Priya Sharma', 5, 'The quality of the frames is absolutely stunning. I ordered a personalized collage frame for my anniversary and it exceeded all expectations. The packaging was also very secure.', true),
('Rahul Verma', 5, 'Amazing LED frames! I bought one for my best friend''s birthday. The light effect is beautiful and it makes for a perfect night lamp. Highly recommend Vinayak Frames.', true),
('Anjali Desai', 5, 'Very professional service and quick delivery. The finish on the wooden frames gives a very premium look to my living room wall. Will definitely order more.', true);


-- ============================================================
-- 00003_orders_schema.sql
-- ============================================================

-- 1. Create Sequence for Order Numbers
CREATE SEQUENCE IF NOT EXISTS order_number_seq START WITH 10000;

-- 2. Create Orders Table
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_number VARCHAR(50) UNIQUE NOT NULL,
  customer_name VARCHAR(255) NOT NULL,
  customer_phone VARCHAR(50) NOT NULL,
  customer_email VARCHAR(255) NOT NULL,
  address TEXT NOT NULL,
  city VARCHAR(100) NOT NULL,
  state VARCHAR(100) NOT NULL,
  pincode VARCHAR(20) NOT NULL,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  discount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  shipping_charge DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  payment_method VARCHAR(50) NOT NULL DEFAULT 'COD',
  payment_status VARCHAR(50) NOT NULL DEFAULT 'Pending',
  order_status VARCHAR(50) NOT NULL DEFAULT 'Pending',
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Create Order Items Table
CREATE TABLE order_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  product_name VARCHAR(255) NOT NULL,
  product_image TEXT,
  size VARCHAR(100),
  finish VARCHAR(100),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(10,2) NOT NULL,
  total_price DECIMAL(10,2) NOT NULL,
  personalization_details JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Function to generate order number automatically
CREATE OR REPLACE FUNCTION generate_order_number()
RETURNS TRIGGER AS $$
BEGIN
  -- Format: VF-YYYY-XXXXX
  NEW.order_number := 'VF-' || to_char(NOW(), 'YYYY') || '-' || LPAD(nextval('order_number_seq')::TEXT, 5, '0');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to attach order number before insert
CREATE TRIGGER before_insert_orders
  BEFORE INSERT ON orders
  FOR EACH ROW
  EXECUTE FUNCTION generate_order_number();

-- Trigger for updated_at
CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- 5. RLS Policies
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Admins can do everything
CREATE POLICY "Allow authenticated users full access to orders" ON orders FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Allow authenticated users full access to order_items" ON order_items FOR ALL USING (auth.role() = 'authenticated');

-- Public users can't read/update/delete orders directly. They can only insert via the RPC function below (which uses security definer).

-- 6. RPC Function for Secure Order Placement
-- This function calculates the actual total on the server to prevent malicious client inputs.
CREATE OR REPLACE FUNCTION place_order(
  p_customer_name VARCHAR,
  p_customer_phone VARCHAR,
  p_customer_email VARCHAR,
  p_address TEXT,
  p_city VARCHAR,
  p_state VARCHAR,
  p_pincode VARCHAR,
  p_payment_method VARCHAR,
  p_items JSONB -- Array of { product_id, image, size, finish, quantity, personalization }
) RETURNS UUID AS $$
DECLARE
  v_order_id UUID;
  v_item JSONB;
  v_product RECORD;
  v_size_price DECIMAL(10,2);
  v_unit_price DECIMAL(10,2);
  v_subtotal DECIMAL(10,2) := 0;
  v_is_led BOOLEAN;
BEGIN
  -- 1. Create the order draft
  INSERT INTO orders (
    customer_name, customer_phone, customer_email, address, city, state, pincode, payment_method, order_status
  ) VALUES (
    p_customer_name, p_customer_phone, p_customer_email, p_address, p_city, p_state, p_pincode, p_payment_method, 'Pending'
  ) RETURNING id INTO v_order_id;

  -- 2. Process each item and calculate price securely
  FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
  LOOP
    -- Fetch the base product to ensure it exists and gets its default price/name
    SELECT id, name, price, active INTO v_product FROM products WHERE id = (v_item->>'product_id')::UUID;
    
    IF v_product IS NULL OR v_product.active = false THEN
      RAISE EXCEPTION 'Product % is invalid or inactive', v_item->>'product_id';
    END IF;

    v_unit_price := v_product.price;
    v_is_led := (v_item->>'finish') = 'LED Lighting';

    -- If a size is provided, fetch its specific price
    IF v_item->>'size' IS NOT NULL AND v_item->>'size' != '' THEN
      SELECT price INTO v_size_price FROM product_sizes 
      WHERE product_id = v_product.id 
        AND REPLACE(LOWER(size), ' ', '') = REPLACE(LOWER(v_item->>'size'), ' ', '')
        AND is_led = v_is_led
      LIMIT 1;

      IF v_size_price IS NOT NULL THEN
        v_unit_price := v_size_price;
      ELSE
        -- Fallback: just fetch normal size price if LED match fails
        SELECT price INTO v_size_price FROM product_sizes 
        WHERE product_id = v_product.id 
          AND REPLACE(LOWER(size), ' ', '') = REPLACE(LOWER(v_item->>'size'), ' ', '')
        LIMIT 1;
        
        IF v_size_price IS NOT NULL THEN
          v_unit_price := v_size_price;
        END IF;
      END IF;
    END IF;

    -- Add to subtotal
    v_subtotal := v_subtotal + (v_unit_price * (v_item->>'quantity')::INTEGER);

    -- Insert order item
    INSERT INTO order_items (
      order_id, product_id, product_name, product_image, size, finish, quantity, unit_price, total_price, personalization_details
    ) VALUES (
      v_order_id,
      v_product.id,
      v_product.name,
      v_item->>'image',
      v_item->>'size',
      v_item->>'finish',
      (v_item->>'quantity')::INTEGER,
      v_unit_price,
      v_unit_price * (v_item->>'quantity')::INTEGER,
      v_item->'personalization'
    );
  END LOOP;

  -- 3. Update order totals
  -- Applying hardcoded business rules (Free shipping)
  UPDATE orders 
  SET 
    subtotal = v_subtotal,
    shipping_charge = 0.00,
    total_amount = v_subtotal
  WHERE id = v_order_id;

  RETURN v_order_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- ============================================================
-- 00004_add_tracking_info.sql
-- ============================================================

-- Add tracking information to the orders table
ALTER TABLE orders
ADD COLUMN IF NOT EXISTS awb_number VARCHAR(100),
ADD COLUMN IF NOT EXISTS shipping_provider VARCHAR(100) DEFAULT 'Delhivery',
ADD COLUMN IF NOT EXISTS tracking_url TEXT;

-- Update the comments or metadata if needed
COMMENT ON COLUMN orders.awb_number IS 'Air Waybill number for tracking shipments';
COMMENT ON COLUMN orders.shipping_provider IS 'The logistics partner used for shipping';
COMMENT ON COLUMN orders.tracking_url IS 'Direct link to track the shipment';


-- ============================================================
-- 00004_fix_order_rls.sql
-- ============================================================

-- Migration: Fix Order RLS & Permissions for Guest Checkout
-- Run this in Supabase SQL Editor

-- 1. Grant EXECUTE on place_order function to anon and authenticated roles
-- The function is SECURITY DEFINER so it will bypass RLS internally,
-- but the anon role still needs permission to CALL the function.
GRANT EXECUTE ON FUNCTION place_order TO anon;
GRANT EXECUTE ON FUNCTION place_order TO authenticated;

-- 2. Create a secure RPC for fetching a single order by ID
-- This allows the Order Success page to display order details
-- without giving anon users broad SELECT access to the orders table.
CREATE OR REPLACE FUNCTION get_order_by_id(p_order_id UUID)
RETURNS JSONB AS $$
DECLARE
  v_order JSONB;
BEGIN
  SELECT jsonb_build_object(
    'id', o.id,
    'order_number', o.order_number,
    'customer_name', o.customer_name,
    'customer_phone', o.customer_phone,
    'customer_email', o.customer_email,
    'address', o.address,
    'city', o.city,
    'state', o.state,
    'pincode', o.pincode,
    'subtotal', o.subtotal,
    'discount', o.discount,
    'shipping_charge', o.shipping_charge,
    'total_amount', o.total_amount,
    'payment_method', o.payment_method,
    'payment_status', o.payment_status,
    'order_status', o.order_status,
    'notes', o.notes,
    'created_at', o.created_at,
    'updated_at', o.updated_at,
    'order_items', COALESCE(
      (SELECT jsonb_agg(
        jsonb_build_object(
          'id', oi.id,
          'product_id', oi.product_id,
          'product_name', oi.product_name,
          'product_image', oi.product_image,
          'size', oi.size,
          'finish', oi.finish,
          'quantity', oi.quantity,
          'unit_price', oi.unit_price,
          'total_price', oi.total_price,
          'personalization_details', oi.personalization_details
        )
      ) FROM order_items oi WHERE oi.order_id = o.id),
      '[]'::jsonb
    )
  ) INTO v_order
  FROM orders o
  WHERE o.id = p_order_id;

  IF v_order IS NULL THEN
    RAISE EXCEPTION 'Order not found';
  END IF;

  RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Grant execute on the new function
GRANT EXECUTE ON FUNCTION get_order_by_id TO anon;
GRANT EXECUTE ON FUNCTION get_order_by_id TO authenticated;

-- 3. Allow anonymous users to submit reviews (INSERT only)
-- They still cannot read unapproved reviews or update/delete.
CREATE POLICY "Allow anon insert reviews" ON reviews FOR INSERT WITH CHECK (true);


-- ============================================================
-- 00005_video_reviews_reels_personalization.sql
-- ============================================================

-- Migration: Video Reviews, Reels, and Dynamic Personalization Fields

CREATE TABLE IF NOT EXISTS personalization_fields (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  field_label VARCHAR(255) NOT NULL,
  field_type VARCHAR(50) NOT NULL DEFAULT 'text',
  placeholder TEXT,
  help_text TEXT,
  options TEXT,
  is_required BOOLEAN DEFAULT false,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS customer_video_reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_name VARCHAR(255) NOT NULL,
  review_text TEXT,
  rating INTEGER CHECK (rating >= 1 AND rating <= 5) DEFAULT 5,
  video_url TEXT NOT NULL,
  thumbnail_url TEXT,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  is_active BOOLEAN DEFAULT true,
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reels (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(255),
  description TEXT,
  video_url TEXT NOT NULL,
  thumbnail_url TEXT,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  is_active BOOLEAN DEFAULT true,
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE personalization_fields ENABLE ROW LEVEL SECURITY;
ALTER TABLE customer_video_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE reels ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public can read active personalization_fields" ON personalization_fields FOR SELECT USING (is_active = true);
CREATE POLICY "Public can read active customer_video_reviews" ON customer_video_reviews FOR SELECT USING (is_active = true);
CREATE POLICY "Public can read active reels" ON reels FOR SELECT USING (is_active = true);

CREATE POLICY "Authenticated full access to personalization_fields" ON personalization_fields FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Authenticated full access to customer_video_reviews" ON customer_video_reviews FOR ALL USING (auth.role() = 'authenticated');
CREATE POLICY "Authenticated full access to reels" ON reels FOR ALL USING (auth.role() = 'authenticated');

CREATE TRIGGER update_personalization_fields_updated_at BEFORE UPDATE ON personalization_fields FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customer_video_reviews_updated_at BEFORE UPDATE ON customer_video_reviews FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_reels_updated_at BEFORE UPDATE ON reels FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE INDEX IF NOT EXISTS idx_personalization_fields_product_id ON personalization_fields(product_id);
CREATE INDEX IF NOT EXISTS idx_customer_video_reviews_is_active ON customer_video_reviews(is_active);
CREATE INDEX IF NOT EXISTS idx_reels_is_active ON reels(is_active);


-- ============================================================
-- 00006_storage_setup.sql
-- ============================================================

-- Migration 00006: Setup Storage Buckets and Policies for Videos, Reels, and Images

-- 1. Create or configure public storage buckets
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES 
  ('videos', 'videos', true, 524288000, ARRAY['video/mp4', 'video/webm', 'video/quicktime', 'video/ogg', 'video/x-msvideo', 'video/3gpp']),
  ('reels', 'reels', true, 524288000, ARRAY['video/mp4', 'video/webm', 'video/quicktime', 'video/ogg', 'video/x-msvideo', 'video/3gpp']),
  ('product-images', 'product-images', true, 52428800, ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/svg+xml'])
ON CONFLICT (id) DO UPDATE SET 
  public = true,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- 2. Storage RLS Policies for Public Access & Uploads
-- Clean up existing policies if any
DROP POLICY IF EXISTS "Public can view videos" ON storage.objects;
DROP POLICY IF EXISTS "Public can view reels" ON storage.objects;
DROP POLICY IF EXISTS "Public can view product-images" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can upload videos" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can upload reels" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can upload product-images" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can update videos" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can update reels" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can update product-images" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can delete videos" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can delete reels" ON storage.objects;
DROP POLICY IF EXISTS "Anyone can delete product-images" ON storage.objects;

-- SELECT policies (Public CDN Read)
CREATE POLICY "Public can view videos" 
  ON storage.objects FOR SELECT 
  USING (bucket_id = 'videos');

CREATE POLICY "Public can view reels" 
  ON storage.objects FOR SELECT 
  USING (bucket_id = 'reels');

CREATE POLICY "Public can view product-images" 
  ON storage.objects FOR SELECT 
  USING (bucket_id = 'product-images');

-- INSERT policies (Allow authenticated & anon for admin app uploads)
CREATE POLICY "Anyone can upload videos" 
  ON storage.objects FOR INSERT 
  WITH CHECK (bucket_id = 'videos');

CREATE POLICY "Anyone can upload reels" 
  ON storage.objects FOR INSERT 
  WITH CHECK (bucket_id = 'reels');

CREATE POLICY "Anyone can upload product-images" 
  ON storage.objects FOR INSERT 
  WITH CHECK (bucket_id = 'product-images');

-- UPDATE policies
CREATE POLICY "Anyone can update videos" 
  ON storage.objects FOR UPDATE 
  USING (bucket_id = 'videos');

CREATE POLICY "Anyone can update reels" 
  ON storage.objects FOR UPDATE 
  USING (bucket_id = 'reels');

CREATE POLICY "Anyone can update product-images" 
  ON storage.objects FOR UPDATE 
  USING (bucket_id = 'product-images');

-- DELETE policies (For storage cleanup on delete/replace)
CREATE POLICY "Anyone can delete videos" 
  ON storage.objects FOR DELETE 
  USING (bucket_id = 'videos');

CREATE POLICY "Anyone can delete reels" 
  ON storage.objects FOR DELETE 
  USING (bucket_id = 'reels');

CREATE POLICY "Anyone can delete product-images" 
  ON storage.objects FOR DELETE 
  USING (bucket_id = 'product-images');


-- ============================================================
-- 00007_razorpay_live_fields.sql
-- ============================================================

-- Migration: 00007_razorpay_live_fields.sql
-- Add Razorpay tracking and audit columns to orders table

ALTER TABLE orders
ADD COLUMN IF NOT EXISTS razorpay_order_id VARCHAR(100),
ADD COLUMN IF NOT EXISTS razorpay_payment_id VARCHAR(100),
ADD COLUMN IF NOT EXISTS razorpay_signature VARCHAR(255),
ADD COLUMN IF NOT EXISTS paid_at TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS payment_failure_reason TEXT;

-- Index for fast lookups by razorpay_order_id
CREATE INDEX IF NOT EXISTS idx_orders_razorpay_order_id ON orders(razorpay_order_id);
CREATE INDEX IF NOT EXISTS idx_orders_razorpay_payment_id ON orders(razorpay_payment_id);

-- Secure RPC to attach razorpay_order_id right after order creation
CREATE OR REPLACE FUNCTION set_razorpay_order_id(
  p_order_id UUID,
  p_razorpay_order_id VARCHAR
) RETURNS VOID AS $$
BEGIN
  UPDATE orders
  SET razorpay_order_id = p_razorpay_order_id,
      updated_at = NOW()
  WHERE id = p_order_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION set_razorpay_order_id TO anon;
GRANT EXECUTE ON FUNCTION set_razorpay_order_id TO authenticated;

-- Secure RPC to confirm payment after server-side HMAC signature verification
CREATE OR REPLACE FUNCTION confirm_razorpay_payment(
  p_order_id UUID,
  p_razorpay_order_id VARCHAR,
  p_razorpay_payment_id VARCHAR,
  p_razorpay_signature VARCHAR
) RETURNS VOID AS $$
BEGIN
  UPDATE orders
  SET 
    payment_status = 'Paid',
    order_status = 'Confirmed',
    razorpay_order_id = COALESCE(p_razorpay_order_id, razorpay_order_id),
    razorpay_payment_id = p_razorpay_payment_id,
    razorpay_signature = p_razorpay_signature,
    paid_at = NOW(),
    updated_at = NOW()
  WHERE id = p_order_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION confirm_razorpay_payment TO anon;
GRANT EXECUTE ON FUNCTION confirm_razorpay_payment TO authenticated;

-- Secure RPC to record payment failure
CREATE OR REPLACE FUNCTION record_payment_failure(
  p_order_id UUID,
  p_razorpay_order_id VARCHAR,
  p_reason TEXT
) RETURNS VOID AS $$
BEGIN
  UPDATE orders
  SET 
    payment_status = 'Failed',
    razorpay_order_id = COALESCE(p_razorpay_order_id, razorpay_order_id),
    payment_failure_reason = p_reason,
    updated_at = NOW()
  WHERE id = p_order_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION record_payment_failure TO anon;
GRANT EXECUTE ON FUNCTION record_payment_failure TO authenticated;

-- Update get_order_by_id RPC to include Razorpay fields
CREATE OR REPLACE FUNCTION get_order_by_id(p_order_id UUID)
RETURNS JSONB AS $$
DECLARE
  v_order JSONB;
BEGIN
  SELECT jsonb_build_object(
    'id', o.id,
    'order_number', o.order_number,
    'customer_name', o.customer_name,
    'customer_phone', o.customer_phone,
    'customer_email', o.customer_email,
    'address', o.address,
    'city', o.city,
    'state', o.state,
    'pincode', o.pincode,
    'subtotal', o.subtotal,
    'discount', o.discount,
    'shipping_charge', o.shipping_charge,
    'total_amount', o.total_amount,
    'payment_method', o.payment_method,
    'payment_status', o.payment_status,
    'order_status', o.order_status,
    'razorpay_order_id', o.razorpay_order_id,
    'razorpay_payment_id', o.razorpay_payment_id,
    'paid_at', o.paid_at,
    'payment_failure_reason', o.payment_failure_reason,
    'awb_number', o.awb_number,
    'shipping_provider', o.shipping_provider,
    'tracking_url', o.tracking_url,
    'notes', o.notes,
    'created_at', o.created_at,
    'updated_at', o.updated_at,
    'order_items', COALESCE(
      (SELECT jsonb_agg(
        jsonb_build_object(
          'id', oi.id,
          'product_id', oi.product_id,
          'product_name', oi.product_name,
          'product_image', oi.product_image,
          'size', oi.size,
          'finish', oi.finish,
          'quantity', oi.quantity,
          'unit_price', oi.unit_price,
          'total_price', oi.total_price,
          'personalization_details', oi.personalization_details
        )
      ) FROM order_items oi WHERE oi.order_id = o.id),
      '[]'::jsonb
    )
  ) INTO v_order
  FROM orders o
  WHERE o.id = p_order_id;

  IF v_order IS NULL THEN
    RAISE EXCEPTION 'Order not found';
  END IF;

  RETURN v_order;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION get_order_by_id TO anon;
GRANT EXECUTE ON FUNCTION get_order_by_id TO authenticated;


-- ============================================================
-- 00008_frame_styles_and_customization.sql
-- ============================================================

-- Migration 00008: Dynamic Frame Styles and Customization Management
-- Run this in your Supabase SQL Editor

CREATE TABLE IF NOT EXISTS frame_styles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  image_url TEXT NOT NULL,
  thickness VARCHAR(50) NOT NULL DEFAULT '1 Inch',
  applicable_product_id UUID REFERENCES products(id) ON DELETE SET NULL,
  applicable_sizes TEXT,
  additional_price DECIMAL(10,2) DEFAULT 0.00,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT true,
  is_deleted BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE frame_styles ENABLE ROW LEVEL SECURITY;

-- Drop old policies if re-running
DROP POLICY IF EXISTS "Public can view active frame_styles" ON frame_styles;
DROP POLICY IF EXISTS "Authenticated full access to frame_styles" ON frame_styles;

-- Allow public read access to active, non-deleted frame styles
CREATE POLICY "Public can view active frame_styles" 
  ON frame_styles FOR SELECT 
  USING (is_active = true AND is_deleted = false);

-- Allow authenticated admins full CRUD access
CREATE POLICY "Authenticated full access to frame_styles" 
  ON frame_styles FOR ALL 
  USING (auth.role() = 'authenticated');

-- Trigger for updated_at
CREATE TRIGGER update_frame_styles_updated_at 
  BEFORE UPDATE ON frame_styles 
  FOR EACH ROW 
  EXECUTE FUNCTION update_updated_at_column();

-- Seed Default 1 Inch and 1.5 Inch Frame Styles
INSERT INTO frame_styles (name, image_url, thickness, display_order, is_active)
VALUES
  ('Classic Wood', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_162125.jpg.jpeg', '1 Inch', 1, true),
  ('Modern Black', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_162341.jpg.jpeg', '1 Inch', 2, true),
  ('Elegant Gold', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_162454.jpg.jpeg', '1 Inch', 3, true),
  ('Vintage Ornate', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_162618.jpg__1_.jpeg', '1 Inch', 4, true),
  ('Sleek White', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_162701.jpg__1_.jpeg', '1 Inch', 5, true),
  ('Premium Texture', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/20260918_163402.jpg.jpeg', '1 Inch', 6, true),
  ('Premium Beading', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/frame_1.5_1.jpg', '1.5 Inch', 7, true),
  ('Royal Gold', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/frame_1.5_2.jpg', '1.5 Inch', 8, true),
  ('Classic Brown', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/frame_1.5_3.jpg', '1.5 Inch', 9, true),
  ('Vintage Wood', 'https://fcyjbljpgdggmomlisxf.supabase.co/storage/v1/object/public/product-images/frames/frame_1.5_4.jpg', '1.5 Inch', 10, true)
ON CONFLICT DO NOTHING;


-- ============================================================
-- 00009_grant_permissions_and_full_seed.sql
-- ============================================================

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


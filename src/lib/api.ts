import { supabase, isSupabaseConfigured } from './supabase';
import { Product, PRODUCTS, CATEGORIES, REVIEWS } from '../data/mockData';

const QUERY_TIMEOUT_MS = 5000;

async function withTimeout<T>(promise: PromiseLike<T>, ms = QUERY_TIMEOUT_MS): Promise<T> {
  return await Promise.race([
    Promise.resolve(promise),
    new Promise<T>((_, reject) =>
      setTimeout(() => reject(new Error('Request timed out')), ms)
    ),
  ]);
}

const toSlug = (value: string) =>
  value.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');

// Map database product to frontend Product interface
const mapProduct = (dbProduct: any): Product => {
  return {
    id: dbProduct.id,
    slug: dbProduct.slug,
    name: dbProduct.name,
    category: dbProduct.categories?.name || 'Uncategorized',
    images: dbProduct.product_images?.map((img: any) => img.image_url) || [],
    description: dbProduct.description,
    rating: Number(dbProduct.rating) || 0,
    reviews: dbProduct.reviews_count || 0,
    price: Number(dbProduct.price),
    originalPrice: dbProduct.original_price ? Number(dbProduct.original_price) : undefined,
    discount: dbProduct.discount || undefined,
    customizable: dbProduct.customizable,
    personalization: {
      photoUpload: dbProduct.photo_upload,
      customName: dbProduct.custom_name,
      customMessage: dbProduct.custom_message,
    },
    stock: dbProduct.stock,
    isNew: dbProduct.is_new,
    isBestSeller: dbProduct.is_best_seller,
    isTrending: dbProduct.is_trending,
    // The sizes and finishes are fetched separately or joined
    sizes: dbProduct.product_sizes?.map((s: any) => ({
      size: s.size,
      price: Number(s.price),
      isLed: s.is_led
    })) || undefined,
    finishTypes: dbProduct.product_finishes?.map((f: any) => f.finish_type) || undefined,
    variants: dbProduct.product_variants?.map((v: any) => ({
      id: v.id,
      name: v.name,
      imageUrl: v.image_url,
      priceAdjustment: Number(v.price_adjustment) || 0
    })) || undefined,
  };
};

export const api = {
  async getProducts() {
    if (!isSupabaseConfigured) return PRODUCTS;
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('products')
          .select(`
            *,
            categories(name),
            product_images(image_url, is_main),
            product_sizes(size, price, is_led),
            product_finishes(finish_type)
          `)
          .eq('active', true)
          .order('created_at', { ascending: false })
      );

      if (error || !data || data.length === 0) {
        if (error) console.error('Error fetching products:', error);
        return PRODUCTS;
      }

      // Sort images so main is first
      data.forEach(p => {
        if (p.product_images) {
          p.product_images.sort((a: any, b: any) => (a.is_main === b.is_main ? 0 : a.is_main ? -1 : 1));
        }
      });

      return data.map(mapProduct);
    } catch (err) {
      console.error('Fallback to local products:', err);
      return PRODUCTS;
    }
  },

  async getProductById(idOrSlug: string) {
    if (!idOrSlug) return null;

    const LEGACY_ID_MAP: Record<string, string> = {
      p1: '5c06c350-f02d-4b01-a6eb-ea65cc87e278',
      p2: '1c4788a4-b8d0-422c-a5e8-6d64ea4f0492',
      p3: '25f39418-8148-49f9-9b49-f12bea38266d',
      p4: '907a5662-ef0a-4541-ae11-d8696cbd246f',
    };

    const findFallbackProduct = () => {
      const legacySlugMap: Record<string, string> = {
        p1: 'personalized-couple-frame',
        p2: 'personalized-baby-birth-frame',
        p3: 'led-heart-lamp',
        p4: 'custom-collage-frame',
      };
      const key = legacySlugMap[idOrSlug] || idOrSlug;
      return PRODUCTS.find(p => p.id === key || p.slug === key) || null;
    };

    if (!isSupabaseConfigured) return findFallbackProduct();

    try {
      const targetId = LEGACY_ID_MAP[idOrSlug] || idOrSlug;
      const targetIsUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(targetId);

      let query = supabase
        .from('products')
        .select(`
          *,
          categories(name),
          product_images(image_url, is_main),
          product_sizes(size, price, is_led),
          product_finishes(finish_type)
        `);

      if (targetIsUuid) {
        query = query.eq('id', targetId);
      } else {
        query = query.eq('slug', targetId);
      }

      const { data, error } = await withTimeout(query.maybeSingle());

      if (error || !data) {
        return findFallbackProduct();
      }
      
      if (data.product_images) {
        data.product_images.sort((a: any, b: any) => (a.is_main === b.is_main ? 0 : a.is_main ? -1 : 1));
      }

      return mapProduct(data);
    } catch (err) {
      console.error('Fallback to local product:', err);
      return findFallbackProduct();
    }
  },

  async getProductsByCategorySlug(slugOrId: string) {
    if (!slugOrId) return [];

    const findFallbackByCategory = () => {
      const clean = toSlug(slugOrId);
      return PRODUCTS.filter(p => toSlug(p.category) === clean);
    };

    if (!isSupabaseConfigured) return findFallbackByCategory();

    try {
      const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(slugOrId);
      let categoryId: string | null = null;

      if (isUuid) {
        categoryId = slugOrId;
      } else {
        const { data: categoryData } = await withTimeout(
          supabase
            .from('categories')
            .select('id, name, slug')
            .eq('slug', slugOrId)
            .maybeSingle()
        );

        if (categoryData?.id) {
          categoryId = categoryData.id;
        } else {
          const cleanSlug = toSlug(slugOrId);
          const { data: allCats } = await withTimeout(
            supabase.from('categories').select('id, name, slug')
          );
          const match = allCats?.find(c => 
            c.slug === slugOrId || 
            toSlug(c.name) === cleanSlug
          );
          if (match) {
            categoryId = match.id;
          }
        }
      }

      if (!categoryId) {
        return findFallbackByCategory();
      }

      const { data, error } = await withTimeout(
        supabase
          .from('products')
          .select(`
            *,
            categories(name),
            product_images(image_url, is_main),
            product_sizes(size, price, is_led),
            product_finishes(finish_type)
          `)
          .eq('category_id', categoryId)
          .eq('active', true)
          .order('created_at', { ascending: false })
      );

      if (error || !data || data.length === 0) {
        if (error) console.error('Error fetching products by category:', error);
        return findFallbackByCategory();
      }

      data.forEach(p => {
        if (p.product_images) {
          p.product_images.sort((a: any, b: any) => (a.is_main === b.is_main ? 0 : a.is_main ? -1 : 1));
        }
      });

      return data.map(mapProduct);
    } catch (err) {
      console.error('Fallback to local category products:', err);
      return findFallbackByCategory();
    }
  },

  async getCategories() {
    if (!isSupabaseConfigured) return CATEGORIES;
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('categories')
          .select('*')
          .eq('active', true)
          .order('created_at', { ascending: true })
      );

      if (error || !data || data.length === 0) {
        if (error) console.error('Error fetching categories:', error);
        return CATEGORIES;
      }

      return data.map(c => ({
        id: c.slug, // Map slug to id for frontend
        slug: c.slug,
        name: c.name,
        image: c.image_url,
      }));
    } catch (err) {
      console.error('Fallback to local categories:', err);
      return CATEGORIES;
    }
  },

  async getSiteSettings() {
    if (!isSupabaseConfigured) return {};
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('site_settings')
          .select('*')
      );

      if (error || !data) {
        if (error) console.error('Error fetching settings:', error);
        return {};
      }

      const settings: Record<string, any> = {};
      data.forEach(row => {
        settings[row.setting_key] = row.setting_value;
      });
      return settings;
    } catch (err) {
      console.error('Error fetching settings:', err);
      return {};
    }
  },

  async getReviews() {
    if (!isSupabaseConfigured) return REVIEWS;
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('reviews')
          .select('*')
          .eq('approved', true)
          .order('created_at', { ascending: false })
      );

      if (error || !data || data.length === 0) {
        if (error) console.error('Error fetching reviews:', error);
        return REVIEWS;
      }

      return data.map(r => ({
        id: r.id,
        name: r.customer_name,
        role: 'Verified Buyer',
        content: r.content,
        rating: r.rating,
        date: new Date(r.created_at).toLocaleDateString(),
      }));
    } catch (err) {
      console.error('Fallback to local reviews:', err);
      return REVIEWS;
    }
  },

  async submitReview(review: { customer_name: string; rating: number; content: string; product_id?: string }) {
    const { data, error } = await supabase
      .from('reviews')
      .insert({
        ...review,
        approved: false, // Default pending admin approval
      })
      .select()
      .single();

    if (error) {
      console.error('Error submitting review:', error);
      throw error;
    }
    return data;
  },

  async placeOrder(orderData: any, items: any[]) {
    const UUID_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

    let activeDbProducts: any[] | null = null;
    const sanitizedItems = [];

    for (const item of items) {
      let resolvedId = item.product_id;

      if (!UUID_REGEX.test(resolvedId)) {
        if (!activeDbProducts) {
          const { data } = await supabase.from('products').select('id, name, slug').eq('active', true);
          activeDbProducts = data || [];
        }
        const match = activeDbProducts.find(p => 
          p.slug === item.product_id || 
          (item.product_name && p.name.toLowerCase().includes(item.product_name.toLowerCase()))
        );
        if (match) {
          resolvedId = match.id;
        } else if (activeDbProducts.length > 0) {
          resolvedId = activeDbProducts[0].id;
        }
      }

      sanitizedItems.push({
        product_id: resolvedId,
        size: item.size || null,
        finish: item.finish || null,
        quantity: Math.max(1, Number(item.quantity) || 1),
        image: item.image || null,
        personalization: item.personalization || null
      });
    }

    const { data, error } = await supabase.rpc('place_order', {
      p_customer_name: (orderData.customer_name || '').trim(),
      p_customer_phone: (orderData.customer_phone || '').trim(),
      p_customer_email: (orderData.customer_email || '').trim(),
      p_address: (orderData.address || '').trim(),
      p_city: (orderData.city || '').trim(),
      p_state: (orderData.state || '').trim(),
      p_pincode: (orderData.pincode || '').trim(),
      p_payment_method: orderData.payment_method || 'COD',
      p_items: sanitizedItems
    });

    if (error) {
      console.error('Supabase placeOrder error details:', {
        message: error.message,
        details: error.details,
        hint: error.hint,
        code: error.code
      });

      const msg = error.message || '';
      if (msg.includes('invalid or inactive')) {
        throw new Error('One of the products in your cart is no longer available. Please refresh your cart.');
      } else if (msg.includes('permission') || error.code === '42501') {
        throw new Error('Permission denied. Please refresh the page and try again.');
      } else if (msg.includes('violates') || msg.includes('constraint')) {
        throw new Error('There was an issue with the order details provided. Please check and try again.');
      } else if (error.code === '22P02') {
        throw new Error('Invalid product identification. Please refresh your cart and try again.');
      }
      throw new Error(msg || 'Unable to place your order right now. Please try again.');
    }

    return data; // Returns order_id UUID
  },

  async getOrder(orderId: string) {
    const { data, error } = await supabase.rpc('get_order_by_id', {
      p_order_id: orderId
    });

    if (error) {
      console.error('Error fetching order:', error);
      throw error;
    }
    return data;
  },

  async getAdminOrders() {
    try {
      const { data, error } = await supabase
        .from('orders')
        .select(`
          *,
          order_items(*)
        `)
        .order('created_at', { ascending: false });

      if (error) {
        console.warn('Note: Could not fetch admin orders from Supabase:', error.message);
        return [];
      }
      return data || [];
    } catch (e: any) {
      console.warn('getAdminOrders exception:', e?.message || e);
      return [];
    }
  },

  async updateOrderStatus(orderId: string, status: string) {
    const { error } = await supabase
      .from('orders')
      .update({ order_status: status })
      .eq('id', orderId);

    if (error) throw error;
  },

  async updateOrderPaymentStatus(orderId: string, status: string) {
    const { error } = await supabase
      .from('orders')
      .update({ payment_status: status })
      .eq('id', orderId);

    if (error) throw error;
  },

  async getDashboardStats() {
    const { data: orders, error } = await supabase
      .from('orders')
      .select('total_amount, order_status, payment_status');

    if (error) {
      console.error('Error fetching stats:', error);
      return null;
    }

    const totalOrders = orders.length;
    const pendingOrders = orders.filter((o: any) => o.order_status === 'Pending').length;
    const processingOrders = orders.filter((o: any) => o.order_status === 'Processing').length;
    const completedOrders = orders.filter((o: any) => o.order_status === 'Delivered').length;
    const cancelledOrders = orders.filter((o: any) => o.order_status === 'Cancelled').length;
    const pendingPayments = orders.filter((o: any) => o.payment_status === 'Pending').length;
    const totalRevenue = orders
      .filter((o: any) => o.order_status !== 'Cancelled')
      .reduce((sum: number, order: any) => sum + Number(order.total_amount), 0);

    return {
      totalOrders,
      pendingOrders,
      processingOrders,
      completedOrders,
      cancelledOrders,
      pendingPayments,
      totalRevenue
    };
  },

  async createDelhiveryShipment(orderDetails: any) {
    const response = await fetch('/api/create-delhivery-shipment', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({ orderDetails })
    });

    const data = await response.json();
    if (!response.ok) {
      throw new Error(data.error || 'Failed to create shipment');
    }
    return data;
  },

  async updateOrderTracking(orderId: string, awb: string) {
    const { error } = await supabase
      .from('orders')
      .update({ awb_number: awb, tracking_url: `https://delhivery.com/tracking?id=${awb}` })
      .eq('id', orderId);

    if (error) throw error;
  },

  // ============================================================
  // VIDEO REVIEWS
  // ============================================================
  async getVideoReviews() {
    if (!isSupabaseConfigured) return [];
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('customer_video_reviews')
          .select('*, products(name)')
          .eq('is_active', true)
          .order('display_order', { ascending: true })
          .order('created_at', { ascending: false })
      );

      if (error || !data) {
        if (error) console.error('Error fetching video reviews:', error);
        return [];
      }

      return data.map((r: any) => ({
        id: r.id,
        customerName: r.customer_name,
        reviewText: r.review_text,
        rating: r.rating,
        videoUrl: r.video_url,
        thumbnailUrl: r.thumbnail_url,
        productName: r.products?.name,
      }));
    } catch (err) {
      console.error('Error fetching video reviews:', err);
      return [];
    }
  },

  // ============================================================
  // REELS
  // ============================================================
  async getReels() {
    if (!isSupabaseConfigured) return [];
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('reels')
          .select('*, products(name)')
          .eq('is_active', true)
          .order('display_order', { ascending: true })
          .order('created_at', { ascending: false })
      );

      if (error || !data) {
        if (error) console.error('Error fetching reels:', error);
        return [];
      }

      return data.map((r: any) => ({
        id: r.id,
        title: r.title,
        description: r.description,
        videoUrl: r.video_url,
        thumbnailUrl: r.thumbnail_url,
        productName: r.products?.name,
      }));
    } catch (err) {
      console.error('Error fetching reels:', err);
      return [];
    }
  },

  // ============================================================
  // PERSONALIZATION FIELDS
  // ============================================================
  async getPersonalizationFields(productId: string) {
    if (!productId || !isSupabaseConfigured) return [];
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('personalization_fields')
          .select('*')
          .eq('product_id', productId)
          .eq('is_active', true)
          .order('display_order', { ascending: true })
      );

      if (error || !data) {
        if (error) console.error('Error fetching personalization fields:', error);
        return [];
      }

      return data.map((f: any) => ({
        id: f.id,
        fieldLabel: f.field_label,
        fieldType: f.field_type,
        placeholder: f.placeholder,
        helpText: f.help_text,
        options: f.options ? JSON.parse(f.options) : [],
        isRequired: f.is_required,
        displayOrder: f.display_order,
        isActive: f.is_active,
      }));
    } catch (err) {
      console.error('Error fetching personalization fields:', err);
      return [];
    }
  },

  // ============================================================
  // FRAME STYLES (DYNAMIC DB)
  // ============================================================
  async getFrameStyles(thickness?: string) {
    try {
      let query = supabase
        .from('frame_styles')
        .select('*')
        .eq('is_active', true)
        .eq('is_deleted', false)
        .order('display_order', { ascending: true })
        .order('created_at', { ascending: true });
      
      if (thickness) {
        query = query.eq('thickness', thickness);
      }

      const { data, error } = await query;
      if (!error && data && data.length > 0) {
        return data.map((f: any) => ({
          id: f.id,
          name: f.name,
          imageUrl: f.image_url,
          thickness: f.thickness,
          additionalPrice: Number(f.additional_price) || 0,
          displayOrder: f.display_order,
          isActive: f.is_active,
        }));
      }
    } catch {}

    // Fallback to site_settings 'frame_styles'
    try {
      const { data } = await supabase
        .from('site_settings')
        .select('setting_value')
        .eq('setting_key', 'frame_styles')
        .maybeSingle();

      if (data?.setting_value && Array.isArray(data.setting_value)) {
        let list = data.setting_value.filter((f: any) => f.isActive !== false);
        if (thickness) {
          list = list.filter((f: any) => f.thickness === thickness);
        }
        return list;
      }
    } catch (e) {
      console.warn('Fallback frame_styles warning:', e);
    }

    return [];
  },

  async getAdminFrameStyles() {
    try {
      const { data, error } = await supabase
        .from('frame_styles')
        .select('*')
        .eq('is_deleted', false)
        .order('display_order', { ascending: true })
        .order('created_at', { ascending: false });

      if (!error && data && data.length > 0) {
        return data.map((f: any) => ({
          id: f.id,
          name: f.name,
          imageUrl: f.image_url,
          thickness: f.thickness,
          additionalPrice: Number(f.additional_price) || 0,
          displayOrder: f.display_order,
          isActive: f.is_active,
          createdAt: f.created_at,
        }));
      }
    } catch {}

    try {
      const { data } = await supabase
        .from('site_settings')
        .select('setting_value')
        .eq('setting_key', 'frame_styles')
        .maybeSingle();

      if (data?.setting_value && Array.isArray(data.setting_value)) {
        return data.setting_value;
      }
    } catch {}

    return [];
  },

  async saveFrameStyle(frame: any) {
    const isNew = !frame.id || String(frame.id).startsWith('temp_') || String(frame.id).startsWith('frame-');
    const id = isNew ? undefined : frame.id;
    const payload = {
      name: frame.name,
      image_url: frame.imageUrl,
      thickness: frame.thickness || '1 Inch',
      additional_price: Number(frame.additionalPrice) || 0,
      display_order: Number(frame.displayOrder) || 0,
      is_active: frame.isActive !== false,
      is_deleted: false,
    };

    let savedId = id;
    let savedInTable = false;

    try {
      if (id) {
        const { data, error } = await supabase.from('frame_styles').update(payload).eq('id', id).select().single();
        if (!error && data) {
          savedId = data.id;
          savedInTable = true;
        }
      } else {
        const { data, error } = await supabase.from('frame_styles').insert(payload).select().single();
        if (!error && data) {
          savedId = data.id;
          savedInTable = true;
        }
      }
    } catch {}

    // Always sync with site_settings 'frame_styles'
    try {
      const { data: stRow } = await supabase.from('site_settings').select('setting_value').eq('setting_key', 'frame_styles').maybeSingle();
      let currentList = (stRow?.setting_value && Array.isArray(stRow.setting_value)) ? [...stRow.setting_value] : [];
      const itemToSave = {
        id: savedId || ('frame-' + Date.now()),
        name: frame.name,
        imageUrl: frame.imageUrl,
        thickness: frame.thickness || '1 Inch',
        additionalPrice: Number(frame.additionalPrice) || 0,
        displayOrder: Number(frame.displayOrder) || 0,
        isActive: frame.isActive !== false,
        createdAt: frame.createdAt || new Date().toISOString(),
      };

      const existingIdx = currentList.findIndex((f: any) => f.id === itemToSave.id);
      if (existingIdx >= 0) {
        currentList[existingIdx] = itemToSave;
      } else {
        currentList.push(itemToSave);
      }
      currentList.sort((a, b) => (a.displayOrder || 0) - (b.displayOrder || 0));

      if (stRow) {
        await supabase.from('site_settings').update({ setting_value: currentList, updated_at: new Date().toISOString() }).eq('setting_key', 'frame_styles');
      } else {
        await supabase.from('site_settings').insert({ setting_key: 'frame_styles', setting_value: currentList });
      }
    } catch (e) {
      if (!savedInTable) throw e;
    }

    return { success: true, id: savedId };
  },

  async deleteFrameStyle(id: string) {
    try {
      await supabase.from('frame_styles').update({ is_deleted: true, is_active: false }).eq('id', id);
    } catch {}

    try {
      const { data: stRow } = await supabase.from('site_settings').select('setting_value').eq('setting_key', 'frame_styles').maybeSingle();
      if (stRow?.setting_value && Array.isArray(stRow.setting_value)) {
        const updated = stRow.setting_value.filter((f: any) => f.id !== id);
        await supabase.from('site_settings').update({ setting_value: updated, updated_at: new Date().toISOString() }).eq('setting_key', 'frame_styles');
      }
    } catch {}

    return { success: true };
  },

  // ============================================================
  // PRODUCT SIZES & PRICES (DYNAMIC DB)
  // ============================================================
  async getProductSizes(productId: string) {
    if (!productId || !isSupabaseConfigured) return [];
    const isUuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(productId);
    if (!isUuid) return [];
    try {
      const { data, error } = await withTimeout(
        supabase
          .from('product_sizes')
          .select('*')
          .eq('product_id', productId)
          .order('price', { ascending: true })
      );

      if (error) {
        console.error('Error fetching product sizes:', error);
        return [];
      }
      return data || [];
    } catch (err) {
      console.error('Error fetching product sizes:', err);
      return [];
    }
  },

  async saveProductSize(sizeData: { id?: string; product_id: string; size: string; price: number; is_led?: boolean }) {
    if (sizeData.id) {
      const { data, error } = await supabase
        .from('product_sizes')
        .update({
          size: sizeData.size,
          price: sizeData.price,
          is_led: !!sizeData.is_led,
        })
        .eq('id', sizeData.id)
        .select()
        .single();
      if (error) throw error;
      return data;
    } else {
      const { data, error } = await supabase
        .from('product_sizes')
        .insert({
          product_id: sizeData.product_id,
          size: sizeData.size,
          price: sizeData.price,
          is_led: !!sizeData.is_led,
        })
        .select()
        .single();
      if (error) throw error;
      return data;
    }
  },

  async deleteProductSize(sizeId: string) {
    const { error } = await supabase
      .from('product_sizes')
      .delete()
      .eq('id', sizeId);
    if (error) throw error;
    return true;
  },
};


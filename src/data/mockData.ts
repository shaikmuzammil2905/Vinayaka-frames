export type FinishType = 'Glitter' | 'Glossy' | 'Matte' | 'Fiber Glass / Acrylic' | 'LED Lighting';

export interface SizeOption {
  size: string;
  price: number;
}

export interface ProductVariant {
  id: string;
  name: string;
  imageUrl?: string;
  priceAdjustment: number;
}

export interface Product {
  id: string;
  slug?: string;
  name: string;
  category: string;
  images: string[];
  description: string;
  rating: number;
  reviews: number;
  sizes?: SizeOption[];
  finishTypes?: FinishType[];
  variants?: ProductVariant[];
  price: number;
  originalPrice?: number;
  discount?: number;
  customizable: boolean;
  personalization?: {
    photoUpload: boolean;
    customName: boolean;
    customMessage: boolean;
  };
  stock: boolean;
  isNew?: boolean;
  isBestSeller?: boolean;
  isTrending?: boolean;
}

export const FRAME_SIZES: SizeOption[] = [
  { size: '8 × 12', price: 349 },
  { size: '12 × 18', price: 549 },
  { size: '16 × 24', price: 1299 },
  { size: '20 × 30', price: 1699 },
  { size: '24 × 36', price: 2449 },
];

export const LED_FRAME_SIZES: SizeOption[] = [
  { size: '8 × 12', price: 549 },
  { size: '12 × 18', price: 999 },
  { size: '16 × 24', price: 1749 },
  { size: '20 × 30', price: 2749 },
  { size: '24 × 36', price: 3749 },
];

export const FRAME_FINISHES: FinishType[] = [
  'Glitter',
  'Glossy',
  'Matte',
  'Fiber Glass / Acrylic',
  'LED Lighting',
];

import dealImage from '../assets/deal-image.png';
import promoImage from '../assets/promo-image.png';
import category2Image from '../assets/category-2.png';
import noEditFramesImage from '../assets/no-edit-frames.png';
import birthdaySpecialBg from '../assets/birthday-special.png';
import grandLookImage from '../assets/grand-look.png';

export interface CategoryItem {
  id: string;
  slug: string;
  name: string;
  image: string;
}

export const CATEGORIES: CategoryItem[] = [
  {
    id: 'god-frames',
    slug: 'god-frames',
    name: 'God Frames',
    image: 'https://images.unsplash.com/photo-1544717305-2782549b5136?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'no-edit-frames',
    slug: 'no-edit-frames',
    name: 'No-Edit Frames',
    image: noEditFramesImage,
  },
  {
    id: 'birthday-frames',
    slug: 'birthday-frames',
    name: 'Birthday Frames',
    image: birthdaySpecialBg,
  },
  {
    id: 'wedding-frames',
    slug: 'wedding-frames',
    name: 'Wedding Frames',
    image: 'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'baby-frames',
    slug: 'baby-frames',
    name: 'Baby Frames',
    image: 'https://images.unsplash.com/photo-1519689680058-324335c77eba?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'death-frames',
    slug: 'death-frames',
    name: 'Death Frames',
    image: 'https://images.unsplash.com/photo-1478147427282-58a87a120781?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'collage-frames',
    slug: 'collage-frames',
    name: 'Collage Frames',
    image: 'https://images.unsplash.com/photo-1507608158173-1dcec673a2e5?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'mosaic-frames',
    slug: 'mosaic-frames',
    name: 'Mosaic Frames',
    image: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'oil-painting',
    slug: 'oil-painting',
    name: 'Oil Painting',
    image: 'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
  {
    id: 'personalized-gifts',
    slug: 'personalized-gifts',
    name: 'Personalized Gifts',
    image: 'https://images.unsplash.com/photo-1512909006721-3d6018887383?ixlib=rb-4.0.3&auto=format&fit=crop&w=500&q=60',
  },
];

export const PRODUCTS: Product[] = [
  {
    id: 'personalized-couple-frame',
    slug: 'personalized-couple-frame',
    name: 'Personalized Couple Frame',
    category: 'Wedding Frames',
    images: [
      'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      grandLookImage,
    ],
    description: 'A beautiful personalized frame to celebrate your love story. Perfect for weddings, anniversaries, or just to say "I love you". Comes with FREE gift packing.',
    rating: 4.8,
    reviews: 124,
    price: 349,
    originalPrice: 499,
    discount: 30,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: true },
    stock: true,
    isNew: true,
    isBestSeller: true,
    isTrending: true,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'personalized-baby-birth-frame',
    slug: 'personalized-baby-birth-frame',
    name: 'Personalized Baby Birth Frame',
    category: 'Baby Frames',
    images: [
      'https://images.unsplash.com/photo-1519689680058-324335c77eba?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: "Capture the precious details of your little one's arrival with this adorable birth details frame.",
    rating: 4.9,
    reviews: 86,
    price: 349,
    originalPrice: 499,
    discount: 30,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: true },
    stock: true,
    isNew: true,
    isBestSeller: true,
    isTrending: false,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'led-heart-lamp',
    slug: 'led-heart-lamp',
    name: 'LED Heart Lamp',
    category: 'Personalized Gifts',
    images: [
      'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      dealImage,
    ],
    description: 'A glowing LED lamp in a beautiful heart shape. Personalize it with a special photo and message.',
    rating: 4.7,
    reviews: 42,
    price: 899,
    originalPrice: 1299,
    discount: 30,
    customizable: true,
    personalization: { photoUpload: true, customName: false, customMessage: true },
    stock: true,
    isNew: false,
    isBestSeller: true,
    isTrending: true,
    sizes: LED_FRAME_SIZES,
    finishTypes: ['LED Lighting', 'Fiber Glass / Acrylic'],
  },
  {
    id: 'custom-collage-frame',
    slug: 'custom-collage-frame',
    name: 'Custom Collage Frame',
    category: 'Collage Frames',
    images: [
      'https://images.unsplash.com/photo-1507608158173-1dcec673a2e5?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Combine up to 9 of your favorite memories in one stunning collage frame.',
    rating: 4.6,
    reviews: 58,
    price: 349,
    originalPrice: 499,
    discount: 30,
    customizable: true,
    personalization: { photoUpload: true, customName: false, customMessage: false },
    stock: true,
    isNew: true,
    isBestSeller: false,
    isTrending: true,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: '3d-crystal-photo-cube',
    slug: '3d-crystal-photo-cube',
    name: '3D Crystal Photo Cube',
    category: 'Personalized Gifts',
    images: [
      'https://images.unsplash.com/photo-1563241527-3004b7be0ffd?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Your 2D photo transformed into a mesmerizing 3D laser engraving inside a premium crystal cube.',
    rating: 4.9,
    reviews: 112,
    price: 1099,
    originalPrice: 1499,
    discount: 26,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: false },
    stock: true,
    isNew: false,
    isBestSeller: true,
    isTrending: true,
  },
  {
    id: 'birthday-special-photo-frame',
    slug: 'birthday-special-photo-frame',
    name: 'Birthday Special Photo Frame',
    category: 'Birthday Frames',
    images: [
      birthdaySpecialBg,
      'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Celebrate birthdays with a custom-designed photo frame featuring wishes, name, and memorable snapshots.',
    rating: 4.8,
    reviews: 74,
    price: 349,
    originalPrice: 549,
    discount: 36,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: true },
    stock: true,
    isNew: true,
    isBestSeller: true,
    isTrending: false,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'divine-god-photo-frame',
    slug: 'divine-god-photo-frame',
    name: 'Divine God Photo Frame',
    category: 'God Frames',
    images: [
      'https://images.unsplash.com/photo-1544717305-2782549b5136?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Sacred and elegant devotional photo frame crafted with rich finish for your pooja room or gifting.',
    rating: 4.9,
    reviews: 95,
    price: 549,
    originalPrice: 799,
    discount: 31,
    customizable: false,
    personalization: { photoUpload: false, customName: false, customMessage: false },
    stock: true,
    isNew: false,
    isBestSeller: true,
    isTrending: false,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'classic-no-edit-frame',
    slug: 'classic-no-edit-frame',
    name: 'Classic No-Edit Photo Frame',
    category: 'No-Edit Frames',
    images: [
      noEditFramesImage,
      category2Image,
    ],
    description: 'Pure, timeless photo framing without digital edits—just your original photograph printed in crisp HD.',
    rating: 4.7,
    reviews: 63,
    price: 349,
    originalPrice: 449,
    discount: 22,
    customizable: true,
    personalization: { photoUpload: true, customName: false, customMessage: false },
    stock: true,
    isNew: true,
    isBestSeller: false,
    isTrending: false,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'mosaic-memory-frame',
    slug: 'mosaic-memory-frame',
    name: 'Mosaic Memory Frame',
    category: 'Mosaic Frames',
    images: [
      'https://images.unsplash.com/photo-1513364776144-60967b0f800f?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Hundreds of small cherished photos blended seamlessly into one main portrait.',
    rating: 4.8,
    reviews: 51,
    price: 549,
    originalPrice: 799,
    discount: 31,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: true },
    stock: true,
    isNew: true,
    isBestSeller: false,
    isTrending: true,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'royal-oil-painting-frame',
    slug: 'royal-oil-painting-frame',
    name: 'Royal Oil Painting Portrait Frame',
    category: 'Oil Painting',
    images: [
      'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
      promoImage,
    ],
    description: 'Turn your portrait into a museum-grade digital oil painting framed with premium wood and acrylic.',
    rating: 4.9,
    reviews: 68,
    price: 699,
    originalPrice: 999,
    discount: 30,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: false },
    stock: true,
    isNew: false,
    isBestSeller: true,
    isTrending: true,
    sizes: FRAME_SIZES,
    finishTypes: FRAME_FINISHES,
  },
  {
    id: 'memorial-tribute-frame',
    slug: 'memorial-tribute-frame',
    name: 'Memorial Tribute Photo Frame',
    category: 'Death Frames',
    images: [
      'https://images.unsplash.com/photo-1478147427282-58a87a120781?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
    ],
    description: 'Dignified and respectful remembrance photo frame with optional name and dates.',
    rating: 4.8,
    reviews: 39,
    price: 549,
    originalPrice: 699,
    discount: 21,
    customizable: true,
    personalization: { photoUpload: true, customName: true, customMessage: true },
    stock: true,
    isNew: false,
    isBestSeller: false,
    isTrending: false,
    sizes: FRAME_SIZES,
    finishTypes: ['Glossy', 'Matte', 'Fiber Glass / Acrylic'],
  },
];

export const REVIEWS = [
  {
    id: 'rev-1',
    name: 'Priya Sharma',
    role: 'Verified Buyer',
    content: 'The quality of the frames is absolutely stunning. I ordered a personalized collage frame for my anniversary and it exceeded all expectations. The packaging was also very secure.',
    rating: 5,
    date: 'Recent',
  },
  {
    id: 'rev-2',
    name: 'Rahul Verma',
    role: 'Verified Buyer',
    content: "Amazing LED frames! I bought one for my best friend's birthday. The light effect is beautiful and it makes for a perfect night lamp. Highly recommend Vinayak Frames.",
    rating: 5,
    date: 'Recent',
  },
  {
    id: 'rev-3',
    name: 'Anjali Desai',
    role: 'Verified Buyer',
    content: 'Very professional service and quick delivery. The finish on the wooden frames gives a very premium look to my living room wall. Will definitely order more.',
    rating: 5,
    date: 'Recent',
  },
];

export const FRAME_STYLES_SEED = [
  { id: 'fs-1', name: 'Classic Black', imageUrl: 'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 1, isActive: true },
  { id: 'fs-2', name: 'Golden Beaded', imageUrl: 'https://images.unsplash.com/photo-1544717305-2782549b5136?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 2, isActive: true },
  { id: 'fs-3', name: 'Royal Mahogany', imageUrl: 'https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 3, isActive: true },
  { id: 'fs-4', name: 'Vintage Ornate', imageUrl: 'https://images.unsplash.com/photo-1507608158173-1dcec673a2e5?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 4, isActive: true },
  { id: 'fs-5', name: 'Sleek White', imageUrl: 'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 5, isActive: true },
  { id: 'fs-6', name: 'Premium Texture', imageUrl: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?auto=format&fit=crop&w=400&q=80', thickness: '1 Inch', additionalPrice: 0, displayOrder: 6, isActive: true },
  { id: 'fs-7', name: 'Premium Beading', imageUrl: 'https://images.unsplash.com/photo-1519689680058-324335c77eba?auto=format&fit=crop&w=400&q=80', thickness: '1.5 Inch', additionalPrice: 0, displayOrder: 7, isActive: true },
  { id: 'fs-8', name: 'Royal Gold', imageUrl: 'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?auto=format&fit=crop&w=400&q=80', thickness: '1.5 Inch', additionalPrice: 0, displayOrder: 8, isActive: true },
  { id: 'fs-9', name: 'Classic Brown', imageUrl: 'https://images.unsplash.com/photo-1512909006721-3d6018887383?auto=format&fit=crop&w=400&q=80', thickness: '1.5 Inch', additionalPrice: 0, displayOrder: 9, isActive: true },
  { id: 'fs-10', name: 'Vintage Wood', imageUrl: 'https://images.unsplash.com/photo-1478147427282-58a87a120781?auto=format&fit=crop&w=400&q=80', thickness: '1.5 Inch', additionalPrice: 0, displayOrder: 10, isActive: true },
];

export const DEFAULT_SITE_SETTINGS = {
  hero: {
    heading: 'Turn Your Memories Into Timeless Frames',
    subtitle: 'Handcrafted personalized photo frames, LED lamps, and thoughtful gifts delivered across India with FREE gift packing.',
  },
  banner: {
    show: true,
    text: '🎁 FREE Gift Packing on Every Order • 🚚 All Over India Delivery Available • ✨ Custom Frames Available',
  },
  contact: {
    phone: '9398277441',
    whatsapp: '9398277441',
    email: 'vinayakframes123@gmail.com',
    address: 'Beside Sai Baba Temple, Hyderabad, Telangana',
  },
  footer: {
    copyright: '© 2026 Vinayak Frames & Gifts. All Rights Reserved.',
  },
};

export const MOCK_DATA = {
  products: PRODUCTS,
  categories: CATEGORIES,
  reviews: REVIEWS,
};

class Product {
  final String id;
  final Map<String, String> names;
  final String categoryKey;
  final String store;
  final double price;
  final String unit;
  final String imageUrl;

  const Product({
    required this.id,
    required this.names,
    required this.categoryKey,
    required this.store,
    required this.price,
    required this.unit,
    required this.imageUrl,
  });

  String getName(String lang) => names[lang] ?? names['FR'] ?? names['EN'] ?? '';
}

const String kAllStoresKey = 'all';

const List<String> availableStores = [
  kAllStoresKey,
  'Super Save',
  'Legon Fresh Market',
  'Palace Hypermarket',
  'MaxMart',
];

const List<Product> dummyProducts = [
  Product(
    id: '1',
    names: {
      'FR': 'Tomates fraîches',
      'EN': 'Fresh Tomatoes',
      'ZH': '新鲜番茄',
      'JA': '新鮮なトマト',
    },
    categoryKey: 'vegetables',
    store: 'Legon Fresh Market',
    price: 15.0,
    unit: '1 kg bowl',
    imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=400',
  ),
  Product(
    id: '2',
    names: {
      'FR': 'Oignons rouges',
      'EN': 'Red Onions',
      'ZH': '红洋葱',
      'JA': '赤玉ねぎ',
    },
    categoryKey: 'vegetables',
    store: 'Super Save',
    price: 12.0,
    unit: '1 kg bowl',
    imageUrl: 'https://images.unsplash.com/photo-1618512496248-a07fe83aa8cb?w=400',
  ),
  Product(
    id: '3',
    names: {
      'FR': 'Riz Parfumé Jasmin',
      'EN': 'Jasmine Fragrant Rice',
      'ZH': '茉莉香米',
      'JA': 'ジャスミンライス',
    },
    categoryKey: 'grains',
    store: 'Palace Hypermarket',
    price: 85.0,
    unit: '5 kg bag',
    imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400',
  ),
  Product(
    id: '4',
    names: {
      'FR': 'Huile de palme Zomi',
      'EN': 'Zomi Palm Oil',
      'ZH': 'Zomi 红棕榈油',
      'JA': 'ゾミ・パームオイル',
    },
    categoryKey: 'spices',
    store: 'Legon Fresh Market',
    price: 48.0,
    unit: '1 L bottle',
    imageUrl: 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400',
  ),
  Product(
    id: '5',
    names: {
      'FR': 'Bananes Plantains',
      'EN': 'Plantain Bananas',
      'ZH': '大蕉',
      'JA': 'プランテンバナナ',
    },
    categoryKey: 'fresh',
    store: 'Super Save',
    price: 20.0,
    unit: '4 pcs bunch',
    imageUrl: 'https://images.unsplash.com/photo-1603833665858-e61d17a86224?w=400',
  ),
  Product(
    id: '6',
    names: {
      'FR': 'Piment frais (Kpakpo)',
      'EN': 'Fresh Chili Pepper',
      'ZH': '新鲜辣椒',
      'JA': 'フレッシュチリ',
    },
    categoryKey: 'spices',
    store: 'Legon Fresh Market',
    price: 8.0,
    unit: '250 g bowl',
    imageUrl: 'https://images.unsplash.com/photo-1588252303782-cb80119abd6d?w=400',
  ),
  Product(
    id: '7',
    names: {
      'FR': 'Igname Pona',
      'EN': 'Pona Yam',
      'ZH': '波纳山药',
      'JA': 'ポナヤム芋',
    },
    categoryKey: 'tubers',
    store: 'Legon Fresh Market',
    price: 35.0,
    unit: '1 tuber (~2 kg)',
    imageUrl: 'https://images.unsplash.com/photo-1596097635121-14b63b7a0c19?w=400',
  ),
  Product(
    id: '8',
    names: {
      'FR': 'Œufs frais de ferme',
      'EN': 'Fresh Farm Eggs',
      'ZH': '农场鲜鸡蛋',
      'JA': '新鮮な卵',
    },
    categoryKey: 'fresh',
    store: 'MaxMart',
    price: 55.0,
    unit: '1 crate (30 pcs)',
    imageUrl: 'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?w=400',
  ),
  Product(
    id: '9',
    names: {
      'FR': 'Gari blanc fin',
      'EN': 'Fine White Gari',
      'ZH': '精选白加里木薯粉',
      'JA': 'ホワイトガリ',
    },
    categoryKey: 'grains',
    store: 'Super Save',
    price: 22.0,
    unit: '2 kg bag',
    imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=400',
  ),
  Product(
    id: '10',
    names: {
      'FR': 'Gombo frais',
      'EN': 'Fresh Okra',
      'ZH': '新鲜秋葵',
      'JA': '新鮮なオクラ',
    },
    categoryKey: 'vegetables',
    store: 'Legon Fresh Market',
    price: 10.0,
    unit: '500 g bowl',
    imageUrl: 'https://images.unsplash.com/photo-1425543103986-22abb7d7e8d2?w=400',
  ),
  Product(
    id: '11',
    names: {
      'FR': 'Huile végétale',
      'EN': 'Vegetable Cooking Oil',
      'ZH': '植物食用油',
      'JA': '植物油',
    },
    categoryKey: 'spices',
    store: 'MaxMart',
    price: 45.0,
    unit: '1 L bottle',
    imageUrl: 'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=400',
  ),
  Product(
    id: '12',
    names: {
      'FR': 'Patates douces',
      'EN': 'Sweet Potatoes',
      'ZH': '红薯',
      'JA': 'さつまいも',
    },
    categoryKey: 'tubers',
    store: 'Palace Hypermarket',
    price: 18.0,
    unit: '1.5 kg bag',
    imageUrl: 'https://images.unsplash.com/photo-1596097635121-14b63b7a0c19?w=400',
  ),
];

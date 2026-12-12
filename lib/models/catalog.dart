import 'category.dart';
import 'district.dart';
import 'product.dart';

/// Uygulamanın tüm verisi: kategoriler, ilçeler ve ürünler.
class Catalog {
  const Catalog({required this.categories, required this.districts, required this.products});

  final List<Category> categories;
  final List<District> districts;
  final List<Product> products;

  factory Catalog.fromJson(Map<String, dynamic> json) => Catalog(
        categories: (json['categories'] as List<dynamic>)
            .map((e) => Category.fromJson(e as Map<String, dynamic>))
            .toList(),
        districts: (json['districts'] as List<dynamic>)
            .map((e) => District.fromJson(e as Map<String, dynamic>))
            .toList(),
        products: (json['products'] as List<dynamic>)
            .map((e) => Product.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'categories': categories.map((c) => c.toJson()).toList(),
        'districts': districts.map((d) => d.toJson()).toList(),
        'products': products.map((p) => p.toJson()).toList(),
      };

  Category categoryOf(Product p) => categories.firstWhere((c) => c.id == p.categoryId);

  District districtOf(Product p) => districts.firstWhere((d) => d.id == p.districtId);

  District? districtById(String id) {
    for (final d in districts) {
      if (d.id == id) return d;
    }
    return null;
  }

  Category? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  int productCountIn(String districtId) => products.where((p) => p.districtId == districtId).length;

  /// Şu an mevsiminde olan mevsimlik ürünler
  List<Product> seasonalNow(DateTime now) => products.where((p) => p.isSeasonalNow(now)).toList();
}

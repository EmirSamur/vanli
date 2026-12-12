import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vanli/models/catalog.dart';
import 'package:vanli/models/product.dart';
import 'package:vanli/utils/format.dart';

void main() {
  late Catalog catalog;

  setUpAll(() {
    final raw = File('assets/data/catalog.json').readAsStringSync();
    catalog = Catalog.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  });

  group('JSON → model', () {
    test('katalog dosyası eksiksiz okunur', () {
      expect(catalog.categories, hasLength(4));
      expect(catalog.districts, hasLength(13));
      expect(catalog.products.length, greaterThanOrEqualTo(16));
    });

    test('her ürünün kategorisi ve ilçesi tanımlı', () {
      for (final p in catalog.products) {
        expect(catalog.categoryById(p.categoryId), isNotNull, reason: p.id);
        expect(catalog.districtById(p.districtId), isNotNull, reason: p.id);
      }
    });

    test('toJson → fromJson aynı ürünü üretir', () {
      final original = catalog.products.first;
      final copy = Product.fromJson(jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>);
      expect(copy.id, original.id);
      expect(copy.name, original.name);
      expect(copy.price, original.price);
      expect(copy.producer.name, original.producer.name);
      expect(copy.seasonMonths, original.seasonMonths);
      expect(copy.image, original.image);
    });

    test('boş image alanı fotoğrafsız (motif kapaklı) ürün demektir', () {
      final p = catalog.products.first;
      expect(p.image, isNull);
      expect(p.imageAsset, isNull);
    });
  });

  group('Mevsim', () {
    final sirmo = Product.fromJson({
      'id': 's',
      'name': 'Sirmo',
      'categoryId': 'dogal',
      'districtId': 'catak',
      'price': 100,
      'unit': '250 g',
      'description': '',
      'producer': {'name': 'A', 'village': 'B', 'since': 2000},
      'seasonMonths': [4, 5, 6],
    });

    test('mevsim içinde ve dışında', () {
      expect(sirmo.isSeasonalNow(DateTime(2026, 5, 1)), isTrue);
      expect(sirmo.isSeasonalNow(DateTime(2026, 12, 1)), isFalse);
    });

    test('sezon etiketi', () {
      expect(seasonLabel([4, 5, 6]), 'Nisan – Haziran');
      expect(seasonLabel([10, 11, 12, 1, 2]), 'Ekim – Şubat');
      expect(seasonLabel(List.generate(12, (i) => i + 1)), 'Her mevsim');
    });

    test('her mevsim bulunan ürün "mevsiminde" listesine girmez', () {
      final kilim = catalog.products.firstWhere((p) => p.id == 'van-kilimi');
      expect(kilim.isYearRound, isTrue);
      expect(kilim.isSeasonalNow(DateTime(2026, 12, 1)), isFalse);
    });
  });

  group('Fiyat biçimi', () {
    test('binlik ayraç ve kuruş', () {
      expect(formatPrice(420), '420 ₺');
      expect(formatPrice(6400), '6.400 ₺');
      expect(formatPrice(1250.5), '1.250,50 ₺');
      expect(formatPrice(1000000), '1.000.000 ₺');
    });
  });
}

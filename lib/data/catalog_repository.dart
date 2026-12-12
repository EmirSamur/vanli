import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/catalog.dart';

/// Ürün verisini assets/data/catalog.json dosyasından okur.
///
/// Gerçek bir uygulamada bu sınıf bir API'ye istek atardı. Burada aynı JSON
/// yapısı uygulamanın içinden okunuyor (JSON simülasyonu), böylece ekranlar
/// verinin nereden geldiğini bilmeden çalışır.
class CatalogRepository {
  const CatalogRepository({AssetBundle? bundle}) : _bundle = bundle;

  static const assetPath = 'assets/data/catalog.json';

  final AssetBundle? _bundle;

  Future<Catalog> load() async {
    final raw = await (_bundle ?? rootBundle).loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Catalog.fromJson(json);
  }
}

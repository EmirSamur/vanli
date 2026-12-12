import 'package:flutter/material.dart';

/// Vanlı renk paleti: Van Gölü, Urartu bronzu ve Anadolu toprağı.
abstract final class Palette {
  /// Van Gölü turkuazı
  static const lake = Color(0xFF1C6E74);
  static const lakeDeep = Color(0xFF0F4A50);
  static const lakeLight = Color(0xFFCFE6E4);

  /// Urartu bronzu
  static const bronze = Color(0xFFB27838);
  static const bronzeLight = Color(0xFFE8CFA9);

  /// Kök boya kırmızısı (kilim)
  static const madder = Color(0xFF9C3A2A);

  /// Kemik beyazı ve mürekkep
  static const bone = Color(0xFFF5EFE4);
  static const paper = Color(0xFFFBF8F2);
  static const ink = Color(0xFF221C17);
  static const inkMuted = Color(0xFF6B6157);

  /// Koyu tema zeminleri
  static const night = Color(0xFF14110E);
  static const nightCard = Color(0xFF211C17);

  /// Kategori renkleri (kapak zeminleri)
  static const categoryColors = <String, Color>{
    'kahvaltilik': Color(0xFFE9D6B4),
    'dogal': Color(0xFFD3E3D0),
    'el-sanatlari': Color(0xFFEBCFC6),
    'hediyelik': Color(0xFFCFE2E2),
  };

  static const categoryInk = <String, Color>{
    'kahvaltilik': Color(0xFF8A5A22),
    'dogal': Color(0xFF3E6B3A),
    'el-sanatlari': Color(0xFF8E3324),
    'hediyelik': Color(0xFF1C6E74),
  };

  static Color backgroundFor(String categoryId) => categoryColors[categoryId] ?? bronzeLight;

  static Color inkFor(String categoryId) => categoryInk[categoryId] ?? bronze;
}

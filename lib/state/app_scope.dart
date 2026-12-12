import 'package:flutter/material.dart';

import '../models/catalog.dart';
import 'cart_controller.dart';

/// Katalog verisini widget ağacının her yerine ulaştırır.
class CatalogScope extends InheritedWidget {
  const CatalogScope({super.key, required this.catalog, required super.child});

  final Catalog catalog;

  static Catalog of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CatalogScope>();
    assert(scope != null, 'CatalogScope bulunamadı');
    return scope!.catalog;
  }

  @override
  bool updateShouldNotify(CatalogScope oldWidget) => catalog != oldWidget.catalog;
}

/// Sepeti dinleyen widget'lar sepet değişince otomatik yeniden çizilir.
class CartScope extends InheritedNotifier<CartController> {
  const CartScope({super.key, required CartController cart, required super.child})
      : super(notifier: cart);

  static CartController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope bulunamadı');
    return scope!.notifier!;
  }

  /// Sadece işlem yapmak için (ör. butona basınca ekle); yeniden çizim tetiklemez.
  static CartController read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<CartScope>();
    return (element!.widget as CartScope).notifier!;
  }
}

/// Açık / koyu tema tercihi
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController([super.value = ThemeMode.system]);

  void toggle(Brightness current) {
    value = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({super.key, required ThemeController controller, required super.child})
      : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    return scope!.notifier!;
  }
}

/// "Bugün" bilgisini sağlar. Testlerde sabit bir tarih verilebilir,
/// uygulamada cihazın tarihi kullanılır (mevsim hesapları için).
class ClockScope extends InheritedWidget {
  const ClockScope({super.key, this.now, required super.child});

  final DateTime? now;

  static DateTime of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ClockScope>()?.now ?? DateTime.now();

  @override
  bool updateShouldNotify(ClockScope oldWidget) => now != oldWidget.now;
}

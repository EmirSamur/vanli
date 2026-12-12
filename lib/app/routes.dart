import 'package:flutter/material.dart';

import '../models/product.dart';
import '../screens/cart_screen.dart';
import '../screens/home_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/product_list_screen.dart';

/// Named route'lar ve sayfalar arası taşınan argümanlar.
abstract final class AppRoutes {
  static const home = '/';
  static const products = '/urunler';
  static const product = '/urun';
  static const cart = '/sepet';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      home => const HomeScreen(),
      products => ProductListScreen(
          filter: settings.arguments is ProductListArgs
              ? settings.arguments! as ProductListArgs
              : const ProductListArgs(),
        ),
      product => settings.arguments is Product
          ? ProductDetailScreen(product: settings.arguments! as Product)
          : const _NotFound(),
      cart => const CartScreen(),
      _ => const _NotFound(),
    };
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}

/// Ürün listesi ekranına hangi filtrelerle açılacağını taşır (route arguments).
class ProductListArgs {
  const ProductListArgs({this.categoryId, this.districtId, this.seasonalOnly = false, this.focusSearch = false});

  final String? categoryId;
  final String? districtId;
  final bool seasonalOnly;
  final bool focusSearch;
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Aradığın sayfa bulunamadı.')),
      );
}

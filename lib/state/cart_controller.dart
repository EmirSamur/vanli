import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Sepet durumu (simülasyon).
///
/// Ekstra paket kullanmamak için Provider yerine Flutter'ın kendi
/// [ChangeNotifier] sınıfı kullanılır. Ekranlar bu sınıfa CartScope
/// (InheritedNotifier) üzerinden erişir ve her değişiklikte yeniden çizilir.
class CartController extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  /// Sepetteki toplam ürün adedi (rozet için)
  int get count => _items.values.fold<int>(0, (sum, i) => sum + i.quantity);

  double get total => _items.values.fold<double>(0, (sum, i) => sum + i.total);

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  void add(Product product, {int quantity = 1}) {
    assert(quantity > 0);
    final current = _items[product.id];
    _items[product.id] = current == null
        ? CartItem(product: product, quantity: quantity)
        : current.copyWith(quantity: current.quantity + quantity);
    notifyListeners();
  }

  /// Adedi değiştirir; 0 ya da altı verilirse ürün sepetten çıkar.
  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      remove(product);
      return;
    }
    final current = _items[product.id];
    if (current == null) {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    } else {
      _items[product.id] = current.copyWith(quantity: quantity);
    }
    notifyListeners();
  }

  void remove(Product product) {
    if (_items.remove(product.id) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Sepeti üreticilere göre gruplar: "Bu sepetle 3 üreticiye destek oluyorsun"
  Map<String, List<CartItem>> get byProducer {
    final result = <String, List<CartItem>>{};
    for (final item in _items.values) {
      result.putIfAbsent(item.product.producer.name, () => []).add(item);
    }
    return result;
  }

  int get producerCount => byProducer.length;
}

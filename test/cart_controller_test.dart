import 'package:flutter_test/flutter_test.dart';
import 'package:vanli/models/product.dart';
import 'package:vanli/state/cart_controller.dart';

Product _product(String id, double price, String producer) => Product(
      id: id,
      name: id,
      categoryId: 'dogal',
      districtId: 'gevas',
      price: price,
      unit: '1 adet',
      description: '',
      story: '',
      producer: Producer(name: producer, village: 'Köy', since: 2000),
      seasonMonths: const [1],
    );

void main() {
  late CartController cart;
  final peynir = _product('peynir', 420, 'Hasret Ana');
  final bal = _product('bal', 950, 'Rıza Arıcı');
  final kavut = _product('kavut', 180, 'Hasret Ana');

  setUp(() => cart = CartController());

  test('boş sepet', () {
    expect(cart.isEmpty, isTrue);
    expect(cart.count, 0);
    expect(cart.total, 0);
  });

  test('aynı ürün iki kez eklenince adet artar', () {
    cart
      ..add(peynir)
      ..add(peynir, quantity: 2);
    expect(cart.items, hasLength(1));
    expect(cart.quantityOf(peynir), 3);
    expect(cart.total, 1260);
  });

  test('adet 0 yapılınca ürün sepetten çıkar', () {
    cart
      ..add(bal)
      ..setQuantity(bal, 0);
    expect(cart.isEmpty, isTrue);
  });

  test('sepet üreticilere göre gruplanır', () {
    cart
      ..add(peynir)
      ..add(kavut)
      ..add(bal);
    expect(cart.producerCount, 2);
    expect(cart.byProducer['Hasret Ana'], hasLength(2));
    expect(cart.count, 3);
    expect(cart.total, 1550);
  });

  test('değişiklikler dinleyicilere bildirilir', () {
    var calls = 0;
    cart.addListener(() => calls++);
    cart
      ..add(peynir)
      ..setQuantity(peynir, 4)
      ..remove(peynir)
      ..clear(); // boş sepette clear bildirim göndermez
    expect(calls, 3);
  });
}

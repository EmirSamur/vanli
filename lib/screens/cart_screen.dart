import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../state/app_scope.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/motifs/urartu_painters.dart';
import '../widgets/product_cover.dart';

/// Sepet (simülasyon). Ürünler üreticilere göre gruplanır.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final catalog = CatalogScope.of(context);
    final theme = Theme.of(context);
    final groups = cart.byProducer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sepetim'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => cart.clear(),
              child: const Text('Boşalt'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: cart.isEmpty
          ? const _EmptyCart()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                _SupportBanner(producerCount: cart.producerCount),
                for (final entry in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.storefront_outlined, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(entry.key, style: theme.textTheme.titleMedium)),
                        Text(
                          formatPrice(entry.value.fold<double>(0, (s, i) => s + i.total)),
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                  for (final item in entry.value)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            SizedBox.square(
                              dimension: 64,
                              child: ProductCover(
                                product: item.product,
                                motif: catalog.categoryOf(item.product).motif,
                                borderRadius: 12,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.product.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text('${formatPrice(item.product.price)} / ${item.product.unit}',
                                      style: theme.textTheme.bodySmall),
                                  const SizedBox(height: 4),
                                  Text(formatPrice(item.total),
                                      style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
                                ],
                              ),
                            ),
                            QuantityStepper(
                              value: item.quantity,
                              min: 0,
                              onChanged: (v) => cart.setQuantity(item.product, v),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${cart.count} ürün', style: theme.textTheme.bodySmall),
                          Text(formatPrice(cart.total), style: theme.textTheme.headlineSmall),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () => _checkout(context),
                      child: const Text('Siparişi tamamla'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _checkout(BuildContext context) async {
    final cart = CartScope.read(context);
    final producers = cart.producerCount;
    final total = formatPrice(cart.total);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const RosetteLogo(size: 56),
        title: const Text('Siparişin alındı'),
        content: Text(
          '$total tutarındaki siparişin $producers üreticiye iletildi. '
          'Bu bir demo olduğu için gerçek bir ödeme alınmadı.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Tamam')),
        ],
      ),
    );
    cart.clear();
    if (context.mounted) Navigator.popUntil(context, ModalRoute.withName(AppRoutes.home));
  }
}

class _SupportBanner extends StatelessWidget {
  const _SupportBanner({required this.producerCount});

  final int producerCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Palette.lake, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          const RosetteLogo(size: 44, color: Palette.bronzeLight),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(color: Colors.white, height: 1.35),
                children: [
                  const TextSpan(text: 'Bu sepetle '),
                  TextSpan(
                    text: '$producerCount üreticiye',
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.bronzeLight),
                  ),
                  const TextSpan(text: ' doğrudan destek oluyorsun.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(opacity: 0.6, child: RosetteLogo(size: 110, color: theme.colorScheme.secondary)),
            const SizedBox(height: 20),
            Text('Sepetin boş', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Van\'ın üreticilerinden bir şeyler ekle.', textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.products),
              child: const Text('Ürünlere göz at'),
            ),
          ],
        ),
      ),
    );
  }
}

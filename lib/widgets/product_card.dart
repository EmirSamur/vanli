import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../utils/format.dart';
import 'product_cover.dart';

/// GridView'daki ürün kartı. Kapak, detay sayfasına Hero ile uçar.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final category = catalog.categoryOf(product);
    final district = catalog.districtOf(product);
    final theme = Theme.of(context);
    final inCart = CartScope.of(context).quantityOf(product);

    return Semantics(
      button: true,
      label: '${product.name}, ${district.name}, ${formatPrice(product.price)}',
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, AppRoutes.product, arguments: product),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'cover-${product.id}',
                        child: ProductCover(product: product, motif: category.motif, borderRadius: 14),
                      ),
                      if (product.tags.contains('Coğrafi işaretli'))
                        const Positioned(left: 8, top: 8, child: _MiniTag('Coğrafi işaret')),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, height: 1.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 3, 6, 0),
                  child: Text(
                    '${district.name} · ${product.producer.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 2, 0, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatPrice(product.price),
                          style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ),
                      _AddButton(product: product, inCart: inCart),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.product, required this.inCart});

  final Product product;
  final int inCart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton.filledTonal(
      tooltip: '${product.name} ürününü sepete ekle',
      visualDensity: VisualDensity.compact,
      onPressed: () {
        CartScope.read(context).add(product);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            persist: false,
            content: Text('${product.name} sepete eklendi'),
            duration: const Duration(milliseconds: 1400),
            action: SnackBarAction(
              label: 'Sepet',
              onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
            ),
          ));
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
        child: inCart > 0
            ? Text('$inCart', key: ValueKey(inCart), style: TextStyle(fontWeight: FontWeight.w900, color: scheme.primary))
            : const Icon(Icons.add, key: ValueKey('add')),
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
      );
}

import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/product_cover.dart';
import '../widgets/van_map.dart';

/// Ürün detayı: kapak (Hero), fiyat, sezon şeridi, üretici hikâyesi,
/// haritada ilçe ve sepete ekleme.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  Product get product => widget.product;

  void _addToCart() {
    CartScope.read(context).add(product, quantity: _quantity);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        persist: false,
        duration: const Duration(seconds: 3),
        content: Text('$_quantity × ${product.name} sepete eklendi'),
        action: SnackBarAction(label: 'Sepete git', onPressed: () => Navigator.pushNamed(context, AppRoutes.cart)),
      ));
    setState(() => _quantity = 1);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final now = ClockScope.of(context);
    final category = catalog.categoryOf(product);
    final district = catalog.districtOf(product);
    final theme = Theme.of(context);
    final inCart = CartScope.of(context).quantityOf(product);
    final inSeason = product.isInSeason(now);
    final related = catalog.products.where((p) => p.id != product.id && p.districtId == product.districtId).toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 340,
            backgroundColor: Palette.backgroundFor(product.categoryId),
            foregroundColor: Palette.ink,
            actions: const [CartButton(), SizedBox(width: 8)],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'cover-${product.id}',
                child: ProductCover(product: product, motif: category.motif, borderRadius: 0),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${category.name.toUpperCase()} · ${district.name.toUpperCase()}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.secondary,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(product.name, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (inSeason && !product.isYearRound) const TagPill('Şu an mevsiminde'),
                      for (final t in product.tags) TagPill(t),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatPrice(product.price),
                          style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary)),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('/ ${product.unit}', style: theme.textTheme.bodyMedium),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(product.description, style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),

                  const SizedBox(height: 28),
                  _Heading('Sezon', trailing: seasonLabel(product.seasonMonths)),
                  const SizedBox(height: 12),
                  SeasonStrip(months: product.seasonMonths, now: now),
                  if (!inSeason) ...[
                    const SizedBox(height: 10),
                    Text(
                      'Bu ürün şu an mevsiminde değil; sipariş verirsen sezon başında gönderilir.',
                      style: theme.textTheme.bodySmall?.copyWith(color: Palette.madder),
                    ),
                  ],

                  const SizedBox(height: 28),
                  const _Heading('Üretici'),
                  const SizedBox(height: 12),
                  _ProducerCard(product: product, districtName: district.name),

                  const SizedBox(height: 28),
                  _Heading('Nereden geliyor?', trailing: '${district.name}, Van'),
                  const SizedBox(height: 12),
                  VanMap(
                    districts: catalog.districts,
                    productCounts: {for (final d in catalog.districts) d.id: d.id == district.id ? 1 : 0},
                    selectedId: district.id,
                    compact: true,
                  ),
                  if (related.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const _Heading('Aynı ilçeden diğer ürünler'),
                    const SizedBox(height: 4),
                    for (final p in related)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SizedBox.square(
                          dimension: 52,
                          child: ProductCover(product: p, motif: catalog.categoryOf(p).motif, borderRadius: 12),
                        ),
                        title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(formatPrice(p.price)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.product, arguments: p),
                      ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
          ),
          child: Row(
            children: [
              QuantityStepper(value: _quantity, onChanged: (v) => setState(() => _quantity = v)),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _addToCart,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(inCart > 0 ? 'Ekle (sepette $inCart)' : 'Sepete ekle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Semantics(header: true, child: Text(text, style: theme.textTheme.titleLarge)),
        const SizedBox(width: 12),
        const Expanded(child: MotifDivider(height: 10)),
        if (trailing != null) ...[
          const SizedBox(width: 12),
          Text(trailing!, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary)),
        ],
      ],
    );
  }
}

class _ProducerCard extends StatelessWidget {
  const _ProducerCard({required this.product, required this.districtName});

  final Product product;
  final String districtName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = product.producer;
    final initials = p.name.split(' ').where((s) => s.isNotEmpty).take(2).map((s) => s[0]).join();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Palette.bronze,
                  foregroundColor: Colors.white,
                  child: Text(initials, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: theme.textTheme.titleMedium),
                      Text('${p.village} · ${p.since} yılından beri',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                    ],
                  ),
                ),
              ],
            ),
            if (product.story.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('“${product.story}”', style: theme.textTheme.bodyMedium?.copyWith(height: 1.55, fontStyle: FontStyle.italic)),
            ],
          ],
        ),
      ),
    );
  }
}

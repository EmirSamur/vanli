import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/motifs/urartu_painters.dart';
import '../widgets/product_cover.dart';
import '../widgets/van_map.dart';

/// Ana sayfa: kale siluetli giriş, Van haritası, mevsimin ürünleri ve kategoriler
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final now = ClockScope.of(context);
    final seasonal = catalog.seasonalNow(now);
    final counts = {for (final d in catalog.districts) d.id: catalog.productCountIn(d.id)};

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            RosetteLogo(size: 30),
            SizedBox(width: 10),
            Text('Vanlı'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ürün ara',
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.products,
              arguments: const ProductListArgs(focusSearch: true),
            ),
            icon: const Icon(Icons.search),
          ),
          const ThemeToggleButton(),
          const CartButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const _Hero(),

          const SectionHeader(
            title: 'Haritadan keşfet',
            subtitle: 'Bir ilçeye dokun, oradan gelen ürünleri gör.',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: VanMap(
              districts: catalog.districts,
              productCounts: counts,
              onDistrictTap: (d) => Navigator.pushNamed(
                context,
                AppRoutes.products,
                arguments: ProductListArgs(districtId: d.id),
              ),
            ),
          ),

          SectionHeader(
            title: 'Şu an mevsiminde',
            subtitle: '${monthNames[now.month - 1]} ayında taze bulunanlar',
            action: TextButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.products,
                arguments: const ProductListArgs(seasonalOnly: true),
              ),
              child: const Text('Tümü'),
            ),
          ),
          if (seasonal.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Bu ay mevsimlik ürün yok. Her mevsim bulunan ürünlere göz at.'),
            )
          else
            SizedBox(
              height: 236,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: seasonal.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _SeasonalCard(product: seasonal[i]),
              ),
            ),

          const SectionHeader(title: 'Kategoriler'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: LayoutBuilder(
              builder: (context, c) {
                final columns = c.maxWidth > 700 ? 4 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  children: [
                    for (final category in catalog.categories)
                      _CategoryTile(
                        category: category,
                        count: catalog.products.where((p) => p.categoryId == category.id).length,
                      ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.products),
              icon: const Icon(Icons.grid_view_rounded),
              label: Text('Bütün ürünler (${catalog.products.length})'),
            ),
          ),
          const _Footer(),
        ],
      ),
    );
  }
}

/// Giriş bölümü: Van Gölü renginde kart, altında kale siluetinden burç dişleri
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          color: Palette.lake,
          child: Stack(
            children: [
              const Positioned(
                right: -30,
                top: -30,
                child: Opacity(
                  opacity: 0.18,
                  child: SizedBox.square(
                    dimension: 200,
                    child: CustomPaint(
                      painter: MotifPainter(motif: Motif.rosette, ink: Colors.white, accent: Colors.white, seed: 3),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TUŞPA\'DAN BU YANA',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Palette.bronzeLight,
                        letterSpacing: 2.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Van\'ın üreticisinden\nsofrana.',
                      style: theme.textTheme.displaySmall?.copyWith(color: Colors.white, height: 1.05),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Otlu peynirden savatlı gümüşe, her ürünün bir köyü, bir ustası ve bir mevsimi var.',
                      style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                    ),
                    const SizedBox(height: 112),
                  ],
                ),
              ),
              const Positioned(
                right: 8,
                bottom: 0,
                width: 230,
                height: 104,
                child: CustomPaint(
                  painter: MotifPainter(motif: Motif.fortress, ink: Palette.lakeDeep, accent: Palette.lake),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SeasonalCard extends StatelessWidget {
  const _SeasonalCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final theme = Theme.of(context);
    return SizedBox(
      width: 168,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, AppRoutes.product, arguments: product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'cover-${product.id}',
                child: ProductCover(product: product, motif: catalog.categoryOf(product).motif),
              ),
            ),
            const SizedBox(height: 8),
            Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
            Text(
              seasonLabel(product.seasonMonths),
              style: theme.textTheme.bodySmall?.copyWith(color: Palette.madder, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.count});

  final Category category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = Palette.backgroundFor(category.id);
    final ink = Palette.inkFor(category.id);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.products,
          arguments: ProductListArgs(categoryId: category.id),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: MotifPainter(motif: category.motif, ink: ink, accent: bg),
                ),
              ),
              const SizedBox(height: 10),
              Text(category.name, style: theme.textTheme.titleMedium?.copyWith(color: Palette.ink)),
              Text('$count ürün', style: theme.textTheme.bodySmall?.copyWith(color: Palette.inkMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 0),
      child: Column(
        children: [
          const MotifDivider(),
          const SizedBox(height: 16),
          Text(
            'Van, Urartu krallığının başkenti Tuşpa\'ydı. Uygulamadaki rozet, hayat ağacı, '
            'zikzak bordür ve kale burcu motifleri Urartu sanatından esinlenerek kodla çizildi.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor, height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            'Üreticiler ve fiyatlar örnek amaçlıdır.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
  }
}

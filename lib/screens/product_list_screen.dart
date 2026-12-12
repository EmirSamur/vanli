import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../models/product.dart';
import '../state/app_scope.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/motifs/urartu_painters.dart';
import '../widgets/product_card.dart';

enum SortMode { suggested, priceAsc, priceDesc }

/// Ürün listesi: arama, kategori / ilçe / mevsim filtresi ve GridView
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.filter = const ProductListArgs()});

  final ProductListArgs filter;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late String? _categoryId = widget.filter.categoryId;
  late String? _districtId = widget.filter.districtId;
  late bool _seasonalOnly = widget.filter.seasonalOnly;
  final _search = TextEditingController();
  String _query = '';
  SortMode _sort = SortMode.suggested;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Türkçe karakter duyarlı küçük harf (İ → i, I → ı)
  static String _normalize(String s) =>
      s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

  List<Product> _apply(List<Product> all, DateTime now) {
    final words = _normalize(_query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final result = all.where((p) {
      if (_categoryId != null && p.categoryId != _categoryId) return false;
      if (_districtId != null && p.districtId != _districtId) return false;
      if (_seasonalOnly && !p.isSeasonalNow(now)) return false;
      if (words.isNotEmpty) {
        final haystack = _normalize('${p.name} ${p.description} ${p.producer.name} ${p.tags.join(' ')}');
        if (!words.every(haystack.contains)) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case SortMode.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortMode.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortMode.suggested:
        // Mevsimindeki ürünler önce
        result.sort((a, b) => (b.isSeasonalNow(now) ? 1 : 0).compareTo(a.isSeasonalNow(now) ? 1 : 0));
    }
    return result;
  }

  void _clearFilters() => setState(() {
        _categoryId = null;
        _districtId = null;
        _seasonalOnly = false;
        _query = '';
        _search.clear();
      });

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final now = ClockScope.of(context);
    final products = _apply(catalog.products, now);
    final district = _districtId == null ? null : catalog.districtById(_districtId!);
    final category = _categoryId == null ? null : catalog.categoryById(_categoryId!);
    final title = district != null
        ? '${district.name} ürünleri'
        : category?.name ?? (_seasonalOnly ? 'Mevsimindekiler' : 'Bütün ürünler');
    final hasFilter = _categoryId != null || _districtId != null || _seasonalOnly || _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          PopupMenuButton<SortMode>(
            tooltip: 'Sırala',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: SortMode.suggested, child: Text('Önerilen')),
              PopupMenuItem(value: SortMode.priceAsc, child: Text('Fiyat: artan')),
              PopupMenuItem(value: SortMode.priceDesc, child: Text('Fiyat: azalan')),
            ],
          ),
          const CartButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _search,
                autofocus: widget.filter.focusSearch,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Peynir, bal, kilim, usta adı…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Aramayı temizle',
                          onPressed: () => setState(() {
                            _query = '';
                            _search.clear();
                          }),
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  FilterChip(
                    label: Text('Mevsiminde · ${monthNames[now.month - 1]}'),
                    avatar: Icon(Icons.eco_outlined, size: 18, color: _seasonalOnly ? Colors.white : null),
                    selected: _seasonalOnly,
                    selectedColor: Theme.of(context).colorScheme.tertiary,
                    labelStyle: TextStyle(color: _seasonalOnly ? Colors.white : null, fontWeight: FontWeight.w600),
                    onSelected: (v) => setState(() => _seasonalOnly = v),
                  ),
                  const SizedBox(width: 8),
                  for (final c in catalog.categories) ...[
                    ChoiceChip(
                      label: Text(c.name),
                      selected: _categoryId == c.id,
                      onSelected: (v) => setState(() => _categoryId = v ? c.id : null),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  _DistrictSelector(
                    selectedId: _districtId,
                    onChanged: (id) => setState(() => _districtId = id),
                  ),
                  const Spacer(),
                  Text('${products.length} ürün', style: Theme.of(context).textTheme.labelLarge),
                  if (hasFilter)
                    TextButton(onPressed: _clearFilters, child: const Text('Temizle')),
                ],
              ),
            ),
          ),
          if (products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyResult(onClear: _clearFilters),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  // Telefonda 2, tablette 3–4 sütun
                  final columns = (constraints.crossAxisExtent / 200).floor().clamp(2, 5).toInt();
                  return SliverGrid.builder(
                    itemCount: products.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.62,
                    ),
                    itemBuilder: (context, i) => ProductCard(key: ValueKey(products[i].id), product: products[i]),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DistrictSelector extends StatelessWidget {
  const _DistrictSelector({required this.selectedId, required this.onChanged});

  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final catalog = CatalogScope.of(context);
    final selected = selectedId == null ? null : catalog.districtById(selectedId!);
    return PopupMenuButton<String>(
      tooltip: 'İlçe seç',
      onSelected: (id) => onChanged(id.isEmpty ? null : id),
      itemBuilder: (_) => [
        const PopupMenuItem(value: '', child: Text('Bütün ilçeler')),
        for (final d in catalog.districts)
          PopupMenuItem(value: d.id, child: Text('${d.name} (${catalog.productCountIn(d.id)})')),
      ],
      child: Chip(
        avatar: const Icon(Icons.place_outlined, size: 18),
        label: Text(selected?.name ?? 'Bütün ilçeler'),
        deleteIcon: selected == null ? null : const Icon(Icons.close, size: 16),
        onDeleted: selected == null ? null : () => onChanged(null),
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 120,
            child: Opacity(opacity: 0.5, child: RosetteLogo(size: 120, color: scheme.secondary)),
          ),
          const SizedBox(height: 16),
          Text('Bu filtrelerle ürün bulunamadı', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: onClear, child: const Text('Filtreleri temizle')),
        ],
      ),
    );
  }
}

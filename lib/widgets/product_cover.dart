import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../theme/palette.dart';
import 'motifs/urartu_painters.dart';

/// Ürün kapağı. Ürünün fotoğrafı varsa onu, yoksa kategorisinin Urartu
/// motifini gösterir. Fotoğraf bulunamazsa da motife geri döner.
class ProductCover extends StatelessWidget {
  const ProductCover({super.key, required this.product, required this.motif, this.borderRadius = 18});

  final Product product;
  final Motif motif;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final asset = product.imageAsset;
    final art = _MotifArt(product: product, motif: motif);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: asset == null
          ? art
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stack) => art,
            ),
    );
  }
}

class _MotifArt extends StatelessWidget {
  const _MotifArt({required this.product, required this.motif});

  final Product product;
  final Motif motif;

  @override
  Widget build(BuildContext context) {
    final bg = Palette.backgroundFor(product.categoryId);
    final ink = Palette.inkFor(product.categoryId);
    return Semantics(
      label: '${product.name} için motif kapak',
      child: ColoredBox(
        color: bg,
        child: CustomPaint(
          size: Size.infinite,
          painter: MotifPainter(
            motif: motif,
            ink: ink,
            accent: Palette.bone,
            seed: product.id.codeUnits.fold<int>(0, (a, b) => a + b),
          ),
        ),
      ),
    );
  }
}

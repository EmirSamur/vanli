import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../state/app_scope.dart';
import '../theme/palette.dart';
import '../utils/format.dart';
import 'motifs/urartu_painters.dart';

/// Başlık + altında Urartu zikzak bordürü
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: theme.textTheme.headlineSmall)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                ],
                const SizedBox(height: 10),
                const MotifDivider(width: 96),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// İnce zikzak/baklava bordür
class MotifDivider extends StatelessWidget {
  const MotifDivider({super.key, this.width = double.infinity, this.height = 12});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: ZigzagBandPainter(ink: scheme.secondary, accent: Theme.of(context).scaffoldBackgroundColor),
        ),
      ),
    );
  }
}

/// App bar'daki sepet butonu. Ürün eklenince sayaç zıplar.
class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = CartScope.of(context).count;
    return IconButton(
      tooltip: count == 0 ? 'Sepet' : 'Sepet, $count ürün',
      onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: Palette.madder,
        label: TweenAnimationBuilder<double>(
          key: ValueKey(count),
          tween: Tween(begin: 1.6, end: 1),
          duration: const Duration(milliseconds: 420),
          curve: Curves.elasticOut,
          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          child: Text('$count'),
        ),
        child: const Icon(Icons.shopping_basket_outlined),
      ),
    );
  }
}

/// Açık / koyu tema düğmesi
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final dark = brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? 'Açık temaya geç' : 'Koyu temaya geç',
      onPressed: () => ThemeScope.of(context).toggle(brightness),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => RotationTransition(turns: anim, child: child),
        child: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined, key: ValueKey(dark)),
      ),
    );
  }
}

/// 12 aylık sezon şeridi: ürünün bulunduğu aylar dolu, bu ay işaretli
class SeasonStrip extends StatelessWidget {
  const SeasonStrip({super.key, required this.months, required this.now});

  final List<int> months;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Sezon: ${seasonLabel(months)}',
      child: ExcludeSemantics(
        child: Row(
          children: List.generate(12, (i) {
            final m = i + 1;
            final active = months.contains(m);
            final current = now.month == m;
            return Expanded(
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 250 + i * 30),
                    height: 26,
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: active ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(6),
                      border: current ? Border.all(color: Palette.madder, width: 2.5) : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    monthShort[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: current ? FontWeight.w900 : FontWeight.w500,
                      color: current ? Palette.madder : scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// – 2 + şeklinde adet seçici
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged, this.min = 1});

  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Azalt',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
          IconButton(tooltip: 'Artır', onPressed: () => onChanged(value + 1), icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}

/// "Coğrafi işaretli", "El emeği" gibi küçük etiketler
class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final highlight = text == 'Coğrafi işaretli';
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlight ? Palette.bronze : scheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: highlight ? null : Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: highlight ? Colors.white : scheme.onSurface,
        ),
      ),
    );
  }
}

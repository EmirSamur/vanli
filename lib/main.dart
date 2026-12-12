import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app/routes.dart';
import 'data/catalog_repository.dart';
import 'models/catalog.dart';
import 'state/app_scope.dart';
import 'state/cart_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/motifs/urartu_painters.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VanliApp());
}

/// Uygulamanın kökü: veriyi yükler, sepet ve tema durumunu ağaca dağıtır.
class VanliApp extends StatefulWidget {
  const VanliApp({super.key, this.catalog, this.now});

  /// Testlerde veriyi doğrudan vermek için. Boşsa JSON'dan yüklenir.
  final Catalog? catalog;

  /// Testlerde "bugün"ü sabitlemek için (mevsim hesapları)
  final DateTime? now;

  @override
  State<VanliApp> createState() => _VanliAppState();
}

class _VanliAppState extends State<VanliApp> {
  final _cart = CartController();
  final _theme = ThemeController();
  late final Future<Catalog> _catalog =
      widget.catalog != null ? Future.value(widget.catalog!) : const CatalogRepository().load();

  @override
  void dispose() {
    _cart.dispose();
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _theme,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _theme,
        builder: (context, mode, _) => MaterialApp(
          title: 'Vanlı',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: mode,
          builder: (context, child) => FutureBuilder<Catalog>(
            future: _catalog,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return _Message('Veriler yüklenemedi.\n${snapshot.error}');
              }
              if (!snapshot.hasData) return const _Splash();
              return ClockScope(
                now: widget.now,
                child: CatalogScope(
                  catalog: snapshot.data!,
                  child: CartScope(cart: _cart, child: _PhoneFrame(child: child!)),
                ),
              );
            },
          ),
          initialRoute: AppRoutes.home,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}

/// Geniş ekranlarda (web, tablet) uygulamayı telefon genişliğinde ortalar.
class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  static const _maxWidth = 440.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 600) return child;
        final dark = Theme.of(context).brightness == Brightness.dark;
        return ColoredBox(
          color: dark ? const Color(0xFF0B0908) : const Color(0xFFE9E1D3),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: _maxWidth,
                  maxHeight: math.min(constraints.maxHeight, 900),
                ),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: Size(_maxWidth, math.min(constraints.maxHeight, 900)),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Açılış ekranı: veri yüklenirken rozet döner
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _SpinningRosette(),
              const SizedBox(height: 16),
              Text('Vanlı', style: Theme.of(context).textTheme.headlineMedium),
            ],
          ),
        ),
      );
}

class _SpinningRosette extends StatefulWidget {
  const _SpinningRosette();

  @override
  State<_SpinningRosette> createState() => _SpinningRosetteState();
}

class _SpinningRosetteState extends State<_SpinningRosette> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _c, child: const RosetteLogo(size: 72));
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Material(
        child: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(text, textAlign: TextAlign.center))),
      );
}

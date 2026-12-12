import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vanli/main.dart';
import 'package:vanli/models/catalog.dart';

void main() {
  late Catalog catalog;
  final december = DateTime(2026, 12, 12);

  setUpAll(() {
    catalog = Catalog.fromJson(
      jsonDecode(File('assets/data/catalog.json').readAsStringSync()) as Map<String, dynamic>,
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(VanliApp(catalog: catalog, now: december));
    await tester.pumpAndSettle();
  }

  testWidgets('ana sayfa açılır: başlık, harita ve mevsim bölümü', (tester) async {
    await pumpApp(tester);
    expect(find.text('Vanlı'), findsOneWidget);
    expect(find.text('Haritadan keşfet'), findsOneWidget);
    expect(find.text('Şu an mevsiminde'), findsOneWidget);
  });

  testWidgets('ürün listesi → detay → sepete ekle → sepet', (tester) async {
    await pumpApp(tester);

    // Bütün ürünler
    await tester.scrollUntilVisible(
      find.textContaining('Bütün ürünler'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('Bütün ürünler'));
    await tester.pumpAndSettle();
    expect(find.textContaining('ürün'), findsWidgets);

    // Arama
    await tester.enterText(find.byType(TextField), 'otlu');
    await tester.pumpAndSettle();
    expect(find.text('Van otlu peyniri'), findsOneWidget);

    // Detay
    await tester.tap(find.text('Van otlu peyniri'));
    await tester.pumpAndSettle();
    expect(find.text('Üretici'), findsOneWidget);
    expect(find.text('Hasret Ana'), findsOneWidget);

    // Sepete ekle
    await tester.tap(find.text('Sepete ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Ekle (sepette 1)'), findsOneWidget);

    // Sepet
    await tester.tap(find.byTooltip('Sepet, 1 ürün').first);
    await tester.pumpAndSettle();
    expect(find.text('Sepetim'), findsOneWidget);
    expect(find.textContaining('1 üreticiye'), findsOneWidget);
  });

  testWidgets('tema düğmesi koyu temaya geçirir', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Koyu temaya geç'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Açık temaya geç'), findsOneWidget);
  });
}

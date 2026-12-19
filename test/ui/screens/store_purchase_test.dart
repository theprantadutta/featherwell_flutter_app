import 'package:featherwell_flutter_app/data/purchases/products.dart';
import 'package:featherwell_flutter_app/main.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/services/purchases/billing_client.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/purchases.dart';
import 'package:featherwell_flutter_app/state/services.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:featherwell_flutter_app/ui/screens/store/store_screen.dart';
import 'package:featherwell_flutter_app/ui/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/purchases/fake_billing.dart';

Future<void> _settle(WidgetTester tester, [double seconds = 1]) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<(FakeBillingClient, RecordingAnalytics)> _pump(WidgetTester tester,
    {AppSnapshot snapshot = const AppSnapshot()}) async {
  tester.view.physicalSize = const Size(430, 1400) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final billing = FakeBillingClient(products: const [
    StoreProduct(id: 'remove_ads', displayPrice: '€2.29', price: 2.29, currency: 'EUR'),
    StoreProduct(id: 'pack_knits', displayPrice: '€1.19', price: 1.19, currency: 'EUR'),
  ]);
  final analytics = RecordingAnalytics();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
      audioProvider.overrideWith((ref) async => null),
      billingClientProvider.overrideWithValue(billing),
      analyticsProvider.overrideWithValue(analytics),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: appLocalizationsDelegates,
      home: const StoreScreen(),
    ),
  ));
  await _settle(tester);
  return (billing, analytics);
}

void main() {
  setUp(rootBundle.clear);

  testWidgets('store prices show; products not created yet say Coming soon', (tester) async {
    final (billing, analytics) = await _pump(tester);
    expect(find.text('Remove Ads · €2.29'), findsOneWidget);
    expect(find.text('€1.19'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(3));
    expect(find.textContaining(r'$'), findsNothing, reason: 'no price nobody can pay');
    expect(find.textContaining('saves'), findsNothing);

    // Created in the console later: tapping finds it and opens the sheet, no update needed.
    billing.products = const [
      StoreProduct(id: 'remove_ads', displayPrice: '₹69.00', price: 69, currency: 'INR'),
      StoreProduct(id: 'pack_knits', displayPrice: '₹35.00', price: 35, currency: 'INR'),
      StoreProduct(id: 'pack_blooms', displayPrice: '₹35.00', price: 35, currency: 'INR'),
      StoreProduct(id: 'pack_party', displayPrice: '₹35.00', price: 35, currency: 'INR'),
      StoreProduct(id: 'supporter_bundle', displayPrice: '₹99.00', price: 99, currency: 'INR'),
    ];
    await tester.tap(find.text('Coming soon').last);
    await _settle(tester, 0.3);
    expect(billing.requested, [ProductIds.packParty]);
    expect(find.text('Coming soon'), findsNothing);
    expect(find.text('Remove Ads · ₹69.00'), findsOneWidget);
    expect(find.text('₹99.00'), findsOneWidget);
    expect(find.textContaining('75'), findsOneWidget, reason: 'saves ₹75');
    expect(analytics.events.map((e) => e.$1), contains('store_viewed'));
  });

  testWidgets('buying shows a thank-you and the item turns Owned', (tester) async {
    final (billing, _) = await _pump(tester);
    await tester.tap(find.text('€1.19'));
    await _settle(tester, 0.3);
    expect(billing.requested, [ProductIds.packKnits]);
    billing.emit(paid(ProductIds.packKnits));
    await _settle(tester, 0.5);
    expect(find.text('Thank you! Cozy Knits is yours.'), findsOneWidget);
    expect(find.text('Owned'), findsOneWidget);
    expect(find.text('€1.19'), findsNothing);
  });

  testWidgets('a pending payment says so and unlocks nothing', (tester) async {
    final (billing, _) = await _pump(tester);
    await tester.tap(find.text('Remove Ads · €2.29'));
    await _settle(tester, 0.3);
    billing.emit(pending(ProductIds.removeAds));
    await _settle(tester, 0.5);
    expect(find.textContaining('Your purchase is pending'), findsOneWidget);
    expect(find.text('Owned'), findsNothing);
  });

  testWidgets('the bundle hides once part of it is owned and shows Owned when all is',
      (tester) async {
    await _pump(tester, snapshot: const AppSnapshot(entitlements: {ProductIds.packParty}));
    expect(find.text('Supporter Bundle'), findsNothing);
  });

  testWidgets('owning everything shows Owned on every card', (tester) async {
    await _pump(tester, snapshot: const AppSnapshot(entitlements: ProductIds.bundleContents));
    expect(find.text('Supporter Bundle'), findsOneWidget);
    expect(find.text('Owned'), findsNWidgets(5));
  });

  testWidgets('Restore reports when there is nothing to restore', (tester) async {
    await _pump(tester);
    await tester.ensureVisible(find.text('Restore purchases'));
    await tester.tap(find.text('Restore purchases'));
    await _settle(tester, 0.5);
    expect(find.textContaining('No purchases to restore'), findsOneWidget);
  });
}

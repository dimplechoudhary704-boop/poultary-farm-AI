import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:poultry_app/main.dart';

void main() {
  testWidgets('renders smart farm dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PoultryApp());
    await tester.pumpAndSettle();

    expect(find.text('Good Morning.'), findsOneWidget);
    expect(find.text('Total Birds'), findsOneWidget);
    expect(find.text('AI Health Insight'), findsOneWidget);
  });

  testWidgets('sidebar menu opens active pages', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PoultryApp());
    await tester.pumpAndSettle();

    final menuItems = [
      'Flock Health',
      'Production',
      'Feed Monitor',
      'AI Insights',
      'Reports',
      'Settings',
      'Logout',
      'Dashboard',
    ];

    for (final item in menuItems) {
      await tester.tap(find.text(item).first);
      await tester.pumpAndSettle();
      expect(find.text(item), findsWidgets);
    }
  });

  testWidgets('header actions open panels', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PoultryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search Poultry Farm'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications yet'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('User Profile'), findsOneWidget);
    expect(find.text('Admin Panel'), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uniyo_mobile/main.dart';

void main() {
  testWidgets('App renders without crashing', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: UniYoApp()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(UniYoApp), findsOneWidget);
  });
}
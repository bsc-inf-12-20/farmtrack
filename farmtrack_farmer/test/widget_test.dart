import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmtrack_farmer/main.dart';

void main() {
  testWidgets('FarmTrack Farmer app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmTrackApp(isLoggedIn: false, localeCode: 'en'));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

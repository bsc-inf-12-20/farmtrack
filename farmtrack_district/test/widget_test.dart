import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmtrack_district/main.dart';

void main() {
  testWidgets('FarmTrack District app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmTrackDistrictApp(isLoggedIn: false));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

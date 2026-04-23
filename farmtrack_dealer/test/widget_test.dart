import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmtrack_dealer/main.dart';

void main() {
  testWidgets('FarmTrack Dealer app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmTrackDealerApp(isLoggedIn: false));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

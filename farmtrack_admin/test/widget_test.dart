import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmtrack_admin/main.dart';

void main() {
  testWidgets('FarmTrack Admin app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmTrackAdminApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}

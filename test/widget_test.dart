// IBS SHOP - Basic widget test

import 'package:flutter_test/flutter_test.dart';
import 'package:ibs_shop/main.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const IBSShopApp());

    // Verify that the app title is displayed
    expect(find.text('IBS SHOP'), findsOneWidget);
  });
}

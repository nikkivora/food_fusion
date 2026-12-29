import 'package:flutter_test/flutter_test.dart';

import 'package:food_fusion/main.dart';

void main() {
  testWidgets('Food Fusion app smoke test', (WidgetTester tester) async {
    // App build karein
    await tester.pumpWidget(const FoodFusionApp());

    // Verify karein ki Splash Screen ka text dikh raha hai
    expect(find.text('Food Fusion'), findsOneWidget);
  });
}
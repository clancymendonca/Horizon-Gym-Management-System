import "package:flutter_test/flutter_test.dart";
import "package:horizon_gym_flutter/main.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  testWidgets("Landing screen renders hero, programs and pricing", (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HorizonGymApp());
    await tester.pumpAndSettle();

    expect(find.text("Horizon Gym"), findsWidgets);
    expect(find.text("Admin Login"), findsOneWidget);
    expect(find.text("MAKE YOUR BODY SHAPE"), findsOneWidget);
    expect(find.text("Our Programs"), findsOneWidget);
    expect(find.text("Pricing"), findsOneWidget);
  });
}

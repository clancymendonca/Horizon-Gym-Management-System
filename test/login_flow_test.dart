import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:horizon_gym_flutter/screens/dashboard_screen.dart";
import "package:horizon_gym_flutter/screens/login_screen.dart";
import "package:shared_preferences/shared_preferences.dart";

import "fake_api_client.dart";

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets("successful login navigates to dashboard", (tester) async {
    final api = FakeApiClient();
    await tester.pumpWidget(MaterialApp(home: LoginScreen(apiClient: api)));

    await tester.enterText(find.byType(TextFormField).at(0), "admin");
    await tester.enterText(find.byType(TextFormField).at(1), "admin123");
    await tester.tap(find.text("Sign in to Dashboard"));
    await tester.pumpAndSettle();

    expect(api.loginCalls, 1);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets("failed login shows error and stays on login", (tester) async {
    final api = FakeApiClient(loginResult: false);
    await tester.pumpWidget(MaterialApp(home: LoginScreen(apiClient: api)));

    await tester.enterText(find.byType(TextFormField).at(0), "admin");
    await tester.enterText(find.byType(TextFormField).at(1), "wrongpass");
    await tester.tap(find.text("Sign in to Dashboard"));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsNothing);
    expect(find.text("Invalid username or password"), findsOneWidget);
  });

  testWidgets("empty form shows validation errors", (tester) async {
    final api = FakeApiClient();
    await tester.pumpWidget(MaterialApp(home: LoginScreen(apiClient: api)));

    await tester.tap(find.text("Sign in to Dashboard"));
    await tester.pumpAndSettle();

    expect(find.text("Username is required"), findsOneWidget);
    expect(find.text("Password is required"), findsOneWidget);
    expect(api.loginCalls, 0);
  });
}

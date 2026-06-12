import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:horizon_gym_flutter/screens/dashboard_screen.dart";
import "package:shared_preferences/shared_preferences.dart";

import "fake_api_client.dart";

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildTab(FakeApiClient api, {String role = "admin"}) {
    return MaterialApp(
      home: Scaffold(
        body: MembersTab(
          apiClient: api,
          packages: api.packages,
          role: role,
          onChanged: () async {},
        ),
      ),
    );
  }

  testWidgets("lists members from the API", (tester) async {
    final api = FakeApiClient();
    await tester.pumpWidget(buildTab(api));
    await tester.pumpAndSettle();

    expect(find.text("Alice Strong"), findsOneWidget);
    expect(find.text("Bob Lifting"), findsOneWidget);
  });

  testWidgets("admin sees delete buttons, staff does not", (tester) async {
    final api = FakeApiClient();
    await tester.pumpWidget(buildTab(api, role: "admin"));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsNWidgets(2));

    await tester.pumpWidget(buildTab(api, role: "staff"));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsNothing);
  });

  testWidgets("search filters the member list", (tester) async {
    final api = FakeApiClient();
    await tester.pumpWidget(buildTab(api));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, "Alice");
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text("Alice Strong"), findsOneWidget);
    expect(find.text("Bob Lifting"), findsNothing);
  });
}

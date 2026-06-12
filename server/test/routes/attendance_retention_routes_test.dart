import "package:horizon_gym_server/routes/attendance_routes.dart";
import "package:horizon_gym_server/routes/reports_routes.dart";
import "package:horizon_gym_server/routes/retention_routes.dart";
import "package:test/test.dart";

import "route_test_utils.dart";

void main() {
  group("attendance route validation", () {
    final handler = attendanceRoutes().call;

    test("POST /attendance/check-in requires memberId", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("POST", "/attendance/check-in", {}),
      );
      expect(response.statusCode, 400);
    });

    test("POST /attendance/check-out requires attendanceId", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("POST", "/attendance/check-out", {}),
      );
      expect(response.statusCode, 400);
    });

    test("GET /attendance/member/<id> rejects non-numeric id", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("GET", "/attendance/member/abc"),
      );
      expect(response.statusCode, 400);
    });
  });

  group("retention route validation", () {
    final handler = retentionRoutes().call;

    test("POST /retention/reminders requires memberId", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/retention/reminders", {}),
      );
      expect(response.statusCode, 400);
    });

    test("POST /retention/reminders/bulk rejects unknown target", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/retention/reminders/bulk", {"target": "everyone"}),
      );
      expect(response.statusCode, 400);
    });
  });

  group("reports route validation", () {
    final handler = reportsRoutes().call;

    test("GET /reports/revenue rejects inverted range", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest(
          "GET",
          "/reports/revenue?from=2026-06-01&to=2026-01-01",
        ),
      );
      expect(response.statusCode, 400);
    });
  });
}

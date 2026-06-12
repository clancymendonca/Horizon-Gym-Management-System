import "package:horizon_gym_server/routes/members_routes.dart";
import "package:test/test.dart";

import "route_test_utils.dart";

void main() {
  final handler = membersRoutes().call;

  group("members route validation", () {
    test("GET /members/<id> rejects non-numeric id", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("GET", "/members/abc"),
      );
      expect(response.statusCode, 400);
    });

    test("POST /members requires name, joinDate and package", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/members", {"memberName": "Only Name"}),
      );
      expect(response.statusCode, 400);
    });

    test("PUT /members/<id> requires renewal fields", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PUT", "/members/1", {"memberName": "X"}),
      );
      expect(response.statusCode, 400);
    });

    test("PATCH /members/<id> rejects empty update", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PATCH", "/members/1", {}),
      );
      expect(response.statusCode, 400);
    });

    test("PATCH /members/<id> rejects invalid dateOfBirth", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PATCH", "/members/1", {"dateOfBirth": "not-a-date"}),
      );
      expect(response.statusCode, 400);
    });

    test("PUT /members/<id> rejects non-numeric payment amount before mutating", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PUT", "/members/1", {
          "memberName": "X",
          "membershipPackage": "P",
          "renewaldate": "2026-01-01",
          "payment": {"amount": "not-a-number"},
        }),
      );
      expect(response.statusCode, 400);
    });

    test("PUT /members/<id> rejects non-positive payment amount", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PUT", "/members/1", {
          "memberName": "X",
          "membershipPackage": "P",
          "renewaldate": "2026-01-01",
          "payment": {"amount": "0"},
        }),
      );
      expect(response.statusCode, 400);
    });
  });

  group("members route roles", () {
    test("DELETE /members/<id> forbidden for staff", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("DELETE", "/members/1"),
      );
      expect(response.statusCode, 403);
    });

    test("DELETE /members/<id> forbidden for trainer", () async {
      final response = await withRole(handler, "trainer")(
        jsonRequest("DELETE", "/members/1"),
      );
      expect(response.statusCode, 403);
    });

    test("DELETE /members/<id> allows admin past role check", () async {
      // Invalid id returns 400 after passing the role gate, without
      // touching the database.
      final response = await withRole(handler, "admin")(
        jsonRequest("DELETE", "/members/abc"),
      );
      expect(response.statusCode, 400);
    });
  });
}

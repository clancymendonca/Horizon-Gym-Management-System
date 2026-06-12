import "package:horizon_gym_server/routes/packages_routes.dart";
import "package:test/test.dart";

import "route_test_utils.dart";

void main() {
  final handler = packagesRoutes().call;

  group("packages route roles", () {
    test("POST /packages forbidden for staff", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("POST", "/packages", {
          "packageName": "X",
          "packagePrice": "100",
          "packageDuration": "1 MONTH",
        }),
      );
      expect(response.statusCode, 403);
    });

    test("PUT /packages/<id> forbidden for trainer", () async {
      final response = await withRole(handler, "trainer")(
        jsonRequest("PUT", "/packages/1", {
          "packageName": "X",
          "packagePrice": "100",
          "packageDuration": "1 MONTH",
        }),
      );
      expect(response.statusCode, 403);
    });

    test("DELETE /packages/<id> forbidden for staff", () async {
      final response = await withRole(handler, "staff")(
        jsonRequest("DELETE", "/packages/1"),
      );
      expect(response.statusCode, 403);
    });
  });

  group("packages route validation", () {
    test("PUT /packages/<id> rejects non-numeric id", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("PUT", "/packages/abc", {
          "packageName": "X",
          "packagePrice": "100",
          "packageDuration": "1 MONTH",
        }),
      );
      expect(response.statusCode, 400);
    });

    test("PUT /packages/<id> requires all fields", () async {
      final response = await withRole(handler, "owner")(
        jsonRequest("PUT", "/packages/1", {"packageName": "Only Name"}),
      );
      expect(response.statusCode, 400);
    });

    test("POST /packages requires all fields", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/packages", {"packageName": "Only Name"}),
      );
      expect(response.statusCode, 400);
    });

    test("DELETE /packages/<id> rejects non-numeric id", () async {
      final response = await withRole(handler, "owner")(
        jsonRequest("DELETE", "/packages/abc"),
      );
      expect(response.statusCode, 400);
    });

    test("POST /packages rejects unparseable duration", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/packages", {
          "packageName": "X",
          "packagePrice": "100",
          "packageDuration": "forever",
        }),
      );
      expect(response.statusCode, 400);
    });

    test("POST /packages rejects negative price", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/packages", {
          "packageName": "X",
          "packagePrice": "-100",
          "packageDuration": "1 MONTH",
        }),
      );
      expect(response.statusCode, 400);
    });

    test("PUT /packages/<id> rejects unparseable duration", () async {
      final response = await withRole(handler, "owner")(
        jsonRequest("PUT", "/packages/1", {
          "packageName": "X",
          "packagePrice": "100",
          "packageDuration": "yearly",
        }),
      );
      expect(response.statusCode, 400);
    });
  });
}

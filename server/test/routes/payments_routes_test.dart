import "package:horizon_gym_server/routes/payments_routes.dart";
import "package:test/test.dart";

import "route_test_utils.dart";

void main() {
  final handler = paymentsRoutes().call;

  group("payments route validation", () {
    test("POST /payments requires memberId and amount", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/payments", {"method": "cash"}),
      );
      expect(response.statusCode, 400);
    });

    test("POST /payments rejects non-numeric amount", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/payments", {"memberId": 1, "amount": "abc"}),
      );
      expect(response.statusCode, 400);
    });

    test("POST /payments rejects negative amount", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("POST", "/payments", {"memberId": 1, "amount": "-50"}),
      );
      expect(response.statusCode, 400);
    });

    test("GET /payments/member/<id> rejects non-numeric id", () async {
      final response = await withRole(handler, "admin")(
        jsonRequest("GET", "/payments/member/abc"),
      );
      expect(response.statusCode, 400);
    });
  });
}

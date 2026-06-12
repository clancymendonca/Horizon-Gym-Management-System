import "package:horizon_gym_server/routes/auth_routes.dart";
import "package:test/test.dart";

import "route_test_utils.dart";

void main() {
  final handler = authRoutes().call;

  test("POST /auth/login requires username and password", () async {
    final response = await handler(jsonRequest("POST", "/auth/login", {}));
    expect(response.statusCode, 400);
  });

  test("POST /auth/refresh requires refreshToken", () async {
    final response = await handler(jsonRequest("POST", "/auth/refresh", {}));
    expect(response.statusCode, 400);
  });

  test("GET /auth/verify rejects missing bearer token", () async {
    final response = await handler(jsonRequest("GET", "/auth/verify"));
    expect(response.statusCode, 401);
  });
}

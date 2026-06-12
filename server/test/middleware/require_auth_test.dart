import "package:dart_jsonwebtoken/dart_jsonwebtoken.dart";
import "package:horizon_gym_server/config/env.dart";
import "package:horizon_gym_server/middleware/require_auth.dart";
import "package:horizon_gym_server/services/jwt_service.dart";
import "package:shelf/shelf.dart";
import "package:test/test.dart";

void main() {
  test("returns 401 when auth header is missing", () async {
    final handler = const Pipeline()
        .addMiddleware(requireAuth())
        .addHandler((request) => Response.ok("ok"));

    final response = await handler(Request("GET", Uri.parse("http://localhost/")));
    expect(response.statusCode, 401);
  });

  test("allows request when bearer token is valid", () async {
    final jwt = JwtService().issueToken(userId: 1, username: "admin", role: "admin");
    final handler = const Pipeline().addMiddleware(requireAuth()).addHandler((request) {
      final auth = authFromRequest(request);
      return Response.ok("${auth?.username}:${auth?.role}");
    });

    final response = await handler(
      Request(
        "GET",
        Uri.parse("http://localhost/"),
        headers: {"authorization": "Bearer $jwt"},
      ),
    );
    expect(response.statusCode, 200);
  });

  test("rejects validly-signed token without a userId claim", () async {
    final jwt = JWT({"username": "ghost", "role": "admin"})
        .sign(SecretKey(Env.jwtSecret));
    final handler = const Pipeline()
        .addMiddleware(requireAuth())
        .addHandler((request) => Response.ok("ok"));

    final response = await handler(
      Request(
        "GET",
        Uri.parse("http://localhost/"),
        headers: {"authorization": "Bearer $jwt"},
      ),
    );
    expect(response.statusCode, 401);
  });
}

import "package:horizon_gym_server/middleware/require_role.dart";
import "package:horizon_gym_server/middleware/require_auth.dart";
import "package:shelf/shelf.dart";
import "package:test/test.dart";

void main() {
  test("denies when auth context missing", () async {
    final handler = const Pipeline()
        .addMiddleware(requireRole({"owner"}))
        .addHandler((request) => Response.ok("ok"));

    final response = await handler(Request("GET", Uri.parse("http://localhost/")));
    expect(response.statusCode, 403);
  });

  test("allows when role is allowed", () async {
    final handler = const Pipeline()
        .addMiddleware(requireRole({"owner"}))
        .addHandler((request) => Response.ok("ok"));
    final req = Request(
      "GET",
      Uri.parse("http://localhost/"),
      context: {"auth": const AuthContext(userId: 1, username: "owner", role: "owner")},
    );
    final response = await handler(req);
    expect(response.statusCode, 200);
  });
}

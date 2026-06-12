import "dart:convert";

import "package:horizon_gym_server/middleware/require_auth.dart";
import "package:shelf/shelf.dart";

/// Wraps a handler so every request carries an [AuthContext] with [role],
/// mimicking the global requireAuth middleware in app_router.dart.
Handler withRole(Handler inner, String role) {
  return (request) => inner(
        request.change(
          context: {
            "auth": AuthContext(userId: 1, username: "tester", role: role),
          },
        ),
      );
}

Request jsonRequest(String method, String path, [Map<String, dynamic>? body]) {
  return Request(
    method,
    Uri.parse("http://localhost$path"),
    body: body == null ? null : jsonEncode(body),
    headers: const {"content-type": "application/json"},
  );
}

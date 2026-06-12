import "package:dart_jsonwebtoken/dart_jsonwebtoken.dart";
import "package:shelf/shelf.dart";

import "../core/json_response.dart";
import "../services/jwt_service.dart";

class AuthContext {
  const AuthContext({
    required this.userId,
    required this.username,
    required this.role,
  });

  final int userId;
  final String username;
  final String role;
}

Middleware requireAuth() {
  final jwtService = JwtService();
  return (innerHandler) {
    return (request) async {
      final authHeader = request.headers["authorization"];
      if (authHeader == null || !authHeader.startsWith("Bearer ")) {
        return jsonResponse({"success": false, "error": "Unauthorized"}, statusCode: 401);
      }

      final token = authHeader.substring(7).trim();
      if (token.isEmpty) {
        return jsonResponse({"success": false, "error": "Unauthorized"}, statusCode: 401);
      }

      try {
        final payload = jwtService.verify(token).payload;
        final userId = payload is Map ? (payload["userId"] as num?)?.toInt() : null;
        if (userId == null || userId <= 0) {
          return jsonResponse({"success": false, "error": "Unauthorized"}, statusCode: 401);
        }
        final context = AuthContext(
          userId: userId,
          username: payload["username"]?.toString() ?? "",
          role: payload["role"]?.toString() ?? "",
        );
        final req = request.change(context: {"auth": context});
        return innerHandler(req);
      } on JWTException {
        return jsonResponse({"success": false, "error": "Unauthorized"}, statusCode: 401);
      }
    };
  };
}

AuthContext? authFromRequest(Request request) {
  final auth = request.context["auth"];
  if (auth is AuthContext) return auth;
  return null;
}

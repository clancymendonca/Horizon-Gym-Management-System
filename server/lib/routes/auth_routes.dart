import "dart:convert";
import "dart:math";

import "package:bcrypt/bcrypt.dart";
import "package:shelf/shelf.dart";
import "package:shelf_router/shelf_router.dart";

import "../core/json_response.dart";
import "../core/request_body.dart";
import "../core/token_hash.dart";
import "../data/auth_repository.dart";
import "../data/refresh_token_repository.dart";
import "../middleware/require_auth.dart";
import "../services/jwt_service.dart";

Router authRoutes() {
  final router = Router();
  final repository = AuthRepository();
  final refreshTokens = RefreshTokenRepository();
  final jwtService = JwtService();

  router.post("/auth/login", (Request request) async {
    final body = await parseJsonBody(request);
    final username = body["username"]?.toString() ?? "";
    final password = body["password"]?.toString() ?? "";
    if (username.trim().isEmpty || password.isEmpty) {
      return jsonResponse(
        {"success": false, "error": "Username and password are required"},
        statusCode: 400,
      );
    }

    final admin = await repository.findAdminByUsername(username);
    if (admin == null) {
      return jsonResponse(
        {"success": false, "error": "Invalid username or password"},
        statusCode: 401,
      );
    }

    final hash = admin["password_hash"]?.toString() ?? "";
    final valid = BCrypt.checkpw(password, hash);
    if (!valid) {
      return jsonResponse(
        {"success": false, "error": "Invalid username or password"},
        statusCode: 401,
      );
    }

    final userId = (admin["id"] as num?)?.toInt() ?? 0;
    final uname = admin["username"]?.toString() ?? username;
    final role = admin["role"]?.toString() ?? "admin";
    final token = jwtService.issueToken(userId: userId, username: uname, role: role);
    final refreshToken = _generateRefreshToken();
    await refreshTokens.create(
      userId: userId,
      tokenHash: sha256Token(refreshToken),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );

    return jsonResponse({"success": true, "token": token, "refreshToken": refreshToken});
  });

  router.get(
    "/auth/verify",
    const Pipeline().addMiddleware(requireAuth()).addHandler((Request request) {
      final auth = authFromRequest(request);
      if (auth == null) {
        return jsonResponse({"valid": false}, statusCode: 401);
      }
      return jsonResponse({
        "valid": true,
        "user": {
          "id": auth.userId,
          "username": auth.username,
          "role": auth.role,
        },
      });
    }),
  );

  router.post("/auth/logout", (Request request) async {
    final body = await parseJsonBody(request);
    final refreshToken = body["refreshToken"]?.toString() ?? "";
    if (refreshToken.isNotEmpty) {
      await refreshTokens.revoke(sha256Token(refreshToken));
    }
    return jsonResponse({"success": true});
  });

  router.post("/auth/refresh", (Request request) async {
    final body = await parseJsonBody(request);
    final refreshToken = body["refreshToken"]?.toString() ?? "";
    if (refreshToken.isEmpty) {
      return jsonResponse(
        {"success": false, "error": "refreshToken is required"},
        statusCode: 400,
      );
    }
    final tokenHash = sha256Token(refreshToken);
    // Atomic revoke-and-fetch: concurrent reuse of the same token fails here.
    final stored = await refreshTokens.consume(tokenHash);
    if (stored == null) {
      return jsonResponse({"success": false, "error": "Invalid refresh token"}, statusCode: 401);
    }

    final userId = (stored["userId"] as num?)?.toInt();
    if (userId == null) {
      return jsonResponse({"success": false, "error": "Invalid refresh token"}, statusCode: 401);
    }
    final user = await repository.findAdminById(userId);
    if (user == null) {
      return jsonResponse({"success": false, "error": "User not found"}, statusCode: 401);
    }

    final newRefreshToken = _generateRefreshToken();
    await refreshTokens.create(
      userId: userId,
      tokenHash: sha256Token(newRefreshToken),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );

    final accessToken = jwtService.issueToken(
      userId: userId,
      username: user["username"]?.toString() ?? "",
      role: user["role"]?.toString() ?? "admin",
    );
    return jsonResponse({
      "success": true,
      "token": accessToken,
      "refreshToken": newRefreshToken,
    });
  });

  return router;
}

String _generateRefreshToken() {
  final random = Random.secure();
  final values = List<int>.generate(48, (_) => random.nextInt(256));
  return base64UrlEncode(values);
}

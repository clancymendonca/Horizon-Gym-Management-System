import "package:dart_jsonwebtoken/dart_jsonwebtoken.dart";

import "../config/env.dart";

class JwtService {
  String issueToken({
    required int userId,
    required String username,
    required String role,
  }) {
    final jwt = JWT({
      "userId": userId,
      "username": username,
      "role": role,
    });
    return jwt.sign(
      SecretKey(Env.jwtSecret),
      expiresIn: Duration(days: Env.jwtExpiryDays),
    );
  }

  JWT verify(String token) {
    return JWT.verify(token, SecretKey(Env.jwtSecret));
  }
}

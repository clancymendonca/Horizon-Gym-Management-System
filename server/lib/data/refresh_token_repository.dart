import "package:postgres/postgres.dart";

import "../config/database.dart";

class RefreshTokenRepository {
  Future<void> create({
    required int userId,
    required String tokenHash,
    required DateTime expiresAt,
  }) async {
    final conn = await Database.connection();
    await conn.execute(
      Sql.named("""
        INSERT INTO refresh_tokens (user_id, token_hash, expires_at)
        VALUES (@userId, @tokenHash, @expiresAt)
      """),
      parameters: {"userId": userId, "tokenHash": tokenHash, "expiresAt": expiresAt},
    );
  }

  /// Atomically revokes a still-valid token and returns its row, or null if
  /// the token is unknown, expired, or already revoked. A single UPDATE makes
  /// concurrent refresh attempts with the same token race-safe: only one wins.
  Future<Map<String, dynamic>?> consume(String tokenHash) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        UPDATE refresh_tokens SET revoked_at = NOW()
        WHERE token_hash = @tokenHash
          AND revoked_at IS NULL
          AND expires_at > NOW()
        RETURNING id, user_id AS "userId", expires_at AS "expiresAt"
      """),
      parameters: {"tokenHash": tokenHash},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<void> revoke(String tokenHash) async {
    final conn = await Database.connection();
    await conn.execute(
      Sql.named("""
        UPDATE refresh_tokens SET revoked_at = NOW()
        WHERE token_hash = @tokenHash
      """),
      parameters: {"tokenHash": tokenHash},
    );
  }
}

import "../config/database.dart";
import "package:postgres/postgres.dart";

class AuthRepository {
  Future<Map<String, dynamic>?> findAdminByUsername(String username) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named(
        "SELECT id, username, password_hash, role FROM admin_users WHERE username = @username LIMIT 1",
      ),
      parameters: {"username": username.toLowerCase().trim()},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>?> findAdminById(int id) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named(
        "SELECT id, username, role FROM admin_users WHERE id = @id LIMIT 1",
      ),
      parameters: {"id": id},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }
}

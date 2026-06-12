import "../config/database.dart";
import "package:postgres/postgres.dart";

class PackageRepository {
  Future<List<Map<String, dynamic>>> listPackages() async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          packageid,
          package_name,
          package_price,
          package_duration,
          updated_at
        FROM package_details
        ORDER BY packageid ASC
      """),
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<Map<String, dynamic>?> getPackageByName(String packageName) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT packageid, package_name, package_price, package_duration
        FROM package_details
        WHERE LOWER(package_name) = LOWER(@packageName)
        LIMIT 1
      """),
      parameters: {"packageName": packageName.trim()},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>?> getPackageById(int packageId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT packageid, package_name, package_price, package_duration, updated_at
        FROM package_details
        WHERE packageid = @packageId
        LIMIT 1
      """),
      parameters: {"packageId": packageId},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>> createPackage({
    required String packageName,
    required String packagePrice,
    required String packageDuration,
  }) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        INSERT INTO package_details (package_name, package_price, package_duration)
        VALUES (@packageName, @packagePrice, @packageDuration)
        RETURNING packageid, package_name, package_price, package_duration, updated_at
      """),
      parameters: {
        "packageName": packageName,
        "packagePrice": packagePrice,
        "packageDuration": packageDuration,
      },
    );
    return result.first.toColumnMap();
  }

  Future<int> countMembersUsingPackage(String packageName) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT COUNT(*)::int AS count
        FROM member_details
        WHERE LOWER(membership_package) = LOWER(@packageName)
      """),
      parameters: {"packageName": packageName.trim()},
    );
    if (result.isEmpty) return 0;
    return (result.first.toColumnMap()["count"] as num?)?.toInt() ?? 0;
  }

  Future<void> deletePackage(int packageId) async {
    final conn = await Database.connection();
    await conn.execute(
      Sql.named("DELETE FROM package_details WHERE packageid = @packageId"),
      parameters: {"packageId": packageId},
    );
  }

  /// Updates a package. Returns null when the package does not exist.
  /// Pass [session] to run inside an enclosing transaction.
  Future<Map<String, dynamic>?> updatePackage({
    required int packageId,
    required String packageName,
    required String packagePrice,
    required String packageDuration,
    Session? session,
  }) async {
    final conn = session ?? await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        UPDATE package_details
        SET
          package_name = @packageName,
          package_price = @packagePrice,
          package_duration = @packageDuration,
          updated_at = NOW()
        WHERE packageid = @packageId
        RETURNING packageid, package_name, package_price, package_duration, updated_at
      """),
      parameters: {
        "packageId": packageId,
        "packageName": packageName,
        "packagePrice": packagePrice,
        "packageDuration": packageDuration,
      },
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  /// Re-points members from a renamed package to its new name so that
  /// renewals keep resolving. Returns the number of members updated.
  Future<int> reassignMembers({
    required String fromName,
    required String toName,
    Session? session,
  }) async {
    final conn = session ?? await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        UPDATE member_details
        SET membership_package = @toName, updated_at = NOW()
        WHERE LOWER(membership_package) = LOWER(@fromName)
      """),
      parameters: {"fromName": fromName.trim(), "toName": toName.trim()},
    );
    return result.affectedRows;
  }
}

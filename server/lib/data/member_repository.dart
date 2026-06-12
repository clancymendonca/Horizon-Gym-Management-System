import "../config/database.dart";
import "package:postgres/postgres.dart";

class MemberRepository {
  /// Columns that may be updated through [updateMemberDetails]. Guards the
  /// dynamically-built SET clause against unexpected column names.
  static const _updatableColumns = {
    "member_name",
    "member_phone",
    "member_email",
    "member_address",
    "member_gender",
    "member_image",
    "date_of_birth",
    "member_age",
  };

  Future<List<Map<String, dynamic>>> listMembers({
    int limit = 50,
    int offset = 0,
    String? query,
  }) async {
    final conn = await Database.connection();
    final q = query?.trim() ?? "";
    final result = await conn.execute(
      Sql.named("""
        SELECT
          member_id AS "memberId",
          member_name AS "memberName",
          join_date AS "joinDate",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          member_address AS "memberAddress",
          member_gender AS "memberGender",
          date_of_birth AS "dateOfBirth",
          member_age AS "memberAge",
          member_image AS "memberImage",
          package_expiry AS "packageExpiry",
          last_renewal_date AS "lastRenewalDate"
        FROM member_details
        WHERE (
          @q = '' OR
          LOWER(member_name) LIKE LOWER(@pattern) OR
          LOWER(COALESCE(member_phone, '')) LIKE LOWER(@pattern) OR
          LOWER(COALESCE(member_email, '')) LIKE LOWER(@pattern)
        )
        ORDER BY member_id DESC
        LIMIT @limit OFFSET @offset
      """),
      parameters: {
        "q": q,
        "pattern": "%$q%",
        "limit": limit,
        "offset": offset,
      },
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<int> countMembers({String? query}) async {
    final conn = await Database.connection();
    final q = query?.trim() ?? "";
    final result = await conn.execute(
      Sql.named("""
        SELECT COUNT(*)::int AS count
        FROM member_details
        WHERE (
          @q = '' OR
          LOWER(member_name) LIKE LOWER(@pattern) OR
          LOWER(COALESCE(member_phone, '')) LIKE LOWER(@pattern) OR
          LOWER(COALESCE(member_email, '')) LIKE LOWER(@pattern)
        )
      """),
      parameters: {"q": q, "pattern": "%$q%"},
    );
    if (result.isEmpty) return 0;
    return (result.first.toColumnMap()["count"] as num?)?.toInt() ?? 0;
  }

  Future<Map<String, dynamic>?> getMemberById(int id) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          member_id AS "memberId",
          member_name AS "memberName",
          join_date AS "joinDate",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          member_address AS "memberAddress",
          member_gender AS "memberGender",
          date_of_birth AS "dateOfBirth",
          member_age AS "memberAge",
          member_image AS "memberImage",
          package_expiry AS "packageExpiry",
          last_renewal_date AS "lastRenewalDate"
        FROM member_details
        WHERE member_id = @id
      """),
      parameters: {"id": id},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<Map<String, dynamic>> createMember({
    required String memberName,
    required DateTime joinDate,
    required String membershipPackage,
    String? memberPhone,
    String? memberEmail,
    String? memberAddress,
    String? memberGender,
    DateTime? dateOfBirth,
    int? memberAge,
    String? memberImage,
    required DateTime packageExpiry,
  }) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        INSERT INTO member_details (
          member_name,
          join_date,
          membership_package,
          member_phone,
          member_email,
          member_address,
          member_gender,
          date_of_birth,
          member_age,
          member_image,
          package_expiry
        ) VALUES (
          @memberName,
          @joinDate,
          @membershipPackage,
          @memberPhone,
          @memberEmail,
          @memberAddress,
          @memberGender,
          @dateOfBirth,
          @memberAge,
          @memberImage,
          @packageExpiry
        )
        RETURNING
          member_id AS "memberId",
          member_name AS "memberName",
          join_date AS "joinDate",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          member_address AS "memberAddress",
          member_gender AS "memberGender",
          date_of_birth AS "dateOfBirth",
          member_age AS "memberAge",
          member_image AS "memberImage",
          package_expiry AS "packageExpiry"
      """),
      parameters: {
        "memberName": memberName,
        "joinDate": joinDate,
        "membershipPackage": membershipPackage,
        "memberPhone": memberPhone,
        "memberEmail": memberEmail,
        "memberAddress": memberAddress,
        "memberGender": memberGender,
        "dateOfBirth": dateOfBirth,
        "memberAge": memberAge,
        "memberImage": memberImage,
        "packageExpiry": packageExpiry,
      },
    );
    return result.first.toColumnMap();
  }

  /// Renews a membership. Preserves the original join date and records the
  /// renewal in `last_renewal_date`. Returns null when the member does not
  /// exist. Pass [session] to run inside an enclosing transaction.
  Future<Map<String, dynamic>?> renewMember({
    required int memberId,
    required String memberName,
    required String membershipPackage,
    required DateTime renewalDate,
    required DateTime packageExpiry,
    Session? session,
  }) async {
    final conn = session ?? await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        UPDATE member_details
        SET
          member_name = @memberName,
          membership_package = @membershipPackage,
          last_renewal_date = @renewalDate,
          package_expiry = @packageExpiry,
          updated_at = NOW()
        WHERE member_id = @memberId
        RETURNING
          member_id AS "memberId",
          member_name AS "memberName",
          join_date AS "joinDate",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          member_address AS "memberAddress",
          member_gender AS "memberGender",
          date_of_birth AS "dateOfBirth",
          member_age AS "memberAge",
          member_image AS "memberImage",
          package_expiry AS "packageExpiry",
          last_renewal_date AS "lastRenewalDate"
      """),
      parameters: {
        "memberId": memberId,
        "memberName": memberName,
        "membershipPackage": membershipPackage,
        "renewalDate": renewalDate,
        "packageExpiry": packageExpiry,
      },
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  /// Partially updates member detail columns. [updates] maps column names
  /// to new values; only provided columns are changed.
  Future<Map<String, dynamic>?> updateMemberDetails(
    int memberId,
    Map<String, dynamic> updates,
  ) async {
    if (updates.isEmpty) return getMemberById(memberId);
    final unknown = updates.keys.where((c) => !_updatableColumns.contains(c));
    if (unknown.isNotEmpty) {
      throw ArgumentError("Unknown member columns: ${unknown.join(", ")}");
    }
    final conn = await Database.connection();
    final setClauses = updates.keys.map((column) => "$column = @$column").join(",\n          ");
    final result = await conn.execute(
      Sql.named("""
        UPDATE member_details
        SET
          $setClauses,
          updated_at = NOW()
        WHERE member_id = @memberId
        RETURNING
          member_id AS "memberId",
          member_name AS "memberName",
          join_date AS "joinDate",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          member_address AS "memberAddress",
          member_gender AS "memberGender",
          date_of_birth AS "dateOfBirth",
          member_age AS "memberAge",
          member_image AS "memberImage",
          package_expiry AS "packageExpiry"
      """),
      parameters: {"memberId": memberId, ...updates},
    );
    if (result.isEmpty) return null;
    return result.first.toColumnMap();
  }

  Future<List<Map<String, dynamic>>> listExpiringBetween(
    DateTime start,
    DateTime end,
  ) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          member_id AS "memberId",
          member_name AS "memberName",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          package_expiry AS "packageExpiry"
        FROM member_details
        WHERE package_expiry >= @start AND package_expiry <= @end
        ORDER BY package_expiry ASC
      """),
      parameters: {"start": start, "end": end},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<List<Map<String, dynamic>>> listExpired(DateTime asOf) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT
          member_id AS "memberId",
          member_name AS "memberName",
          membership_package AS "membershipPackage",
          member_phone AS "memberPhone",
          member_email AS "memberEmail",
          package_expiry AS "packageExpiry"
        FROM member_details
        WHERE package_expiry < @asOf
        ORDER BY package_expiry DESC
      """),
      parameters: {"asOf": asOf},
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  Future<List<Map<String, dynamic>>> packageDistribution() async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("""
        SELECT membership_package AS "package", COUNT(*)::int AS "count"
        FROM member_details
        GROUP BY membership_package
        ORDER BY COUNT(*) DESC
      """),
    );
    return result.map((row) => row.toColumnMap()).toList();
  }

  /// Returns true when a member was actually deleted.
  Future<bool> deleteMember(int memberId) async {
    final conn = await Database.connection();
    final result = await conn.execute(
      Sql.named("DELETE FROM member_details WHERE member_id = @memberId"),
      parameters: {"memberId": memberId},
    );
    return result.affectedRows > 0;
  }
}

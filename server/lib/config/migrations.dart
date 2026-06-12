import "dart:io";

import "package:postgres/postgres.dart";

import "database.dart";

/// Applies pending SQL files from [migrationsDir] in lexical order,
/// tracking applied files in a `schema_migrations` table.
Future<void> runMigrations({String? migrationsDir}) async {
  // Resolve the migrations directory whether the server is started from
  // server/ or from the repository root.
  final candidates = [
    ?migrationsDir,
    "db/migrations",
    "server/db/migrations",
  ];
  final dir = candidates
      .map(Directory.new)
      .where((candidate) => candidate.existsSync())
      .firstOrNull;
  if (dir == null) {
    throw StateError(
      "Migrations directory not found (looked in: ${candidates.join(", ")})",
    );
  }

  final conn = await Database.connection();
  await conn.execute("""
    CREATE TABLE IF NOT EXISTS schema_migrations (
      filename TEXT PRIMARY KEY,
      applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
    )
  """);

  final appliedResult = await conn.execute("SELECT filename FROM schema_migrations");
  final applied = appliedResult.map((row) => row[0].toString()).toSet();

  final files = dir
      .listSync()
      .whereType<File>()
      .where((file) => file.path.toLowerCase().endsWith(".sql"))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    if (applied.contains(name)) continue;
    final sql = await file.readAsString();
    await conn.runTx((tx) async {
      await tx.execute(sql, queryMode: QueryMode.simple);
      await tx.execute(
        Sql.named("INSERT INTO schema_migrations (filename) VALUES (@filename)"),
        parameters: {"filename": name},
      );
    });
    print("Applied migration: $name");
  }
}

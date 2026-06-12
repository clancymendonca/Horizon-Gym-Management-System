import "dart:io";

import "package:horizon_gym_server/app_router.dart";
import "package:horizon_gym_server/config/env.dart";
import "package:horizon_gym_server/config/migrations.dart";
import "package:horizon_gym_server/middleware/error_middleware.dart";
import "package:horizon_gym_server/middleware/structured_log_middleware.dart";
import "package:shelf/shelf.dart";
import "package:shelf/shelf_io.dart" as shelf_io;
import "package:shelf_cors_headers/shelf_cors_headers.dart";

Future<void> main() async {
  Env.load();
  Env.validate();
  await runMigrations();

  final corsOrigins = Env.corsOrigins;
  final handler = const Pipeline()
      .addMiddleware(structuredLogMiddleware())
      .addMiddleware(
        corsHeaders(
          originChecker:
              corsOrigins.isEmpty ? originAllowAll : originOneOf(corsOrigins),
        ),
      )
      .addMiddleware(errorMiddleware())
      .addHandler(appRouter().call);

  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    Env.apiPort,
  );
  print("Horizon Gym API listening on ${server.port}");
}

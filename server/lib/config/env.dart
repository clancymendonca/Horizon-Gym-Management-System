import "dart:io";

import "package:dotenv/dotenv.dart";

class Env {
  Env._();

  static DotEnv? _env;

  static const _devJwtSecret = "dev-only-jwt-secret";

  static void load() {
    if (_env != null) return;
    final env = DotEnv(includePlatformEnvironment: true);
    // Resolve the .env file whether the server is started from server/ or
    // from the repository root.
    for (final path in const [".env", "server/.env"]) {
      if (File(path).existsSync()) {
        env.load([path]);
        break;
      }
    }
    _env = env;
  }

  /// Fails fast on unsafe configuration instead of surfacing it later
  /// (e.g. signing tokens with the dev secret in production).
  static void validate() {
    jwtSecret;
  }

  static String get environment => _optional("ENV", "development").toLowerCase();
  static bool get isDevelopment => environment == "development";

  static String get requiredDbHost => _required("DB_HOST");
  static int get requiredDbPort => int.parse(_required("DB_PORT"));
  static String get requiredDbName => _required("DB_NAME");
  static String get requiredDbUser => _required("DB_USER");
  static String get requiredDbPassword => _required("DB_PASSWORD");
  static bool get dbSsl => _optional("DB_SSL", "false").toLowerCase() == "true";

  static String get jwtSecret {
    final value = _optional("JWT_SECRET", _devJwtSecret);
    if (value == _devJwtSecret && !isDevelopment) {
      throw StateError(
        "JWT_SECRET must be set to a strong secret when ENV is not 'development'",
      );
    }
    return value;
  }

  static int get jwtExpiryDays => int.parse(_optional("JWT_EXPIRY_DAYS", "7"));
  static int get apiPort => int.parse(_optional("API_PORT", "8080"));

  /// Comma-separated list of allowed CORS origins. Empty means allow all
  /// (development default).
  static List<String> get corsOrigins => _optional("CORS_ORIGINS", "")
      .split(",")
      .map((origin) => origin.trim())
      .where((origin) => origin.isNotEmpty)
      .toList();

  static String get smtpHost => _optional("SMTP_HOST", "");
  static int get smtpPort => int.parse(_optional("SMTP_PORT", "587"));
  static String get smtpUsername => _optional("SMTP_USERNAME", "");
  static String get smtpPassword => _optional("SMTP_PASSWORD", "");
  static String get smtpFrom => _optional("SMTP_FROM", "");
  static String get smtpFromName => _optional("SMTP_FROM_NAME", "Horizon Gym");
  static bool get smtpSsl => _optional("SMTP_SSL", "false").toLowerCase() == "true";

  static String _required(String key) {
    final value = _env?[key] ?? Platform.environment[key];
    if (value == null || value.trim().isEmpty) {
      throw StateError("Missing required environment variable: $key");
    }
    return value;
  }

  static String _optional(String key, String fallback) {
    final value = _env?[key] ?? Platform.environment[key];
    if (value == null || value.trim().isEmpty) return fallback;
    return value;
  }
}

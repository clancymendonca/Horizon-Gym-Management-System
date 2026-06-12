import "package:postgres/postgres.dart";

import "env.dart";

class Database {
  Database._();

  static Connection? _connection;

  static Future<Connection> connection() async {
    if (_connection != null) return _connection!;

    final conn = await Connection.open(
      Endpoint(
        host: Env.requiredDbHost,
        port: Env.requiredDbPort,
        database: Env.requiredDbName,
        username: Env.requiredDbUser,
        password: Env.requiredDbPassword,
      ),
      settings: ConnectionSettings(
        sslMode: Env.dbSsl ? SslMode.require : SslMode.disable,
      ),
    );
    _connection = conn;
    return conn;
  }

  /// Runs [action] inside a database transaction; any thrown error rolls
  /// back all statements executed through the provided session.
  static Future<T> transaction<T>(Future<T> Function(Session session) action) async {
    final conn = await connection();
    return conn.runTx((tx) => action(tx));
  }
}

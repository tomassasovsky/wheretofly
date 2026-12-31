import 'dart:io';

import 'package:backend/config/app_config.dart';
import 'package:backend/db/postgres_endpoint.dart';
import 'package:postgres/postgres.dart';

/// PostgreSQL access and migration runner.
class Database {
  /// Wraps a [Pool] of connections.
  Database(this._pool);

  final Pool<void> _pool;

  /// Connects to the configured database.
  ///
  /// A pool, because it opens a new connection when one breaks. A single
  /// connection stays closed after Postgres restarts, until the API does too.
  static Future<Database> connect(AppConfig config) async {
    final pool = Pool<void>.withEndpoints(
      [postgresEndpointFor(config)],
      settings: const PoolSettings(
        sslMode: SslMode.disable,
        maxConnectionCount: 5,
        idleCheckAfter: Duration(seconds: 30),
      ),
    );
    return Database(pool);
  }

  /// Runs raw SQL. Each statement can use a different connection.
  Session get connection => _pool;

  /// Applies bundled SQL migrations when the migration file is found.
  Future<void> runMigrations() async {
    const relativePath = 'lib/db/migrations/001_initial.sql';
    final migrationFile = _findMigrationFile(relativePath);
    if (migrationFile == null) {
      stderr.writeln(
        'Warning: migration file not found ($relativePath); '
        'run SQL manually against Postgres.',
      );
      return;
    }
    final sql = await migrationFile.readAsString();
    final statements = sql
        .replaceAll(RegExp(r'--[^\n]*'), '')
        .split(';')
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty);
    for (final statement in statements) {
      await _pool.execute(statement);
    }
  }

  static File? _findMigrationFile(String relativePath) {
    var dir = Directory.current;
    for (var depth = 0; depth < 6; depth++) {
      final candidate = File('${dir.path}/$relativePath');
      if (candidate.existsSync()) return candidate;
      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
    return null;
  }

  /// Closes the Postgres connections.
  Future<void> close() => _pool.close();
}

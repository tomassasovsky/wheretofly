import 'dart:io';

/// Runtime configuration loaded from environment variables.
class AppConfig {
  /// Creates config from explicit values (used in tests and fromEnvironment).
  const AppConfig({
    required this.databaseUrl,
    this.postgresHost,
    this.postgresPort = 5432,
    this.postgresUser = 'dondevolar',
    this.postgresPassword,
    this.postgresDatabase = 'dondevolar',
    required this.redisUrl,
    required this.jwtSecret,
    required this.openAipApiKey,
    required this.photonBaseUrl,
    required this.openMeteoHost,
    required this.weatherCacheDuration,
    this.windOmWasmPath,
    required this.minioEndpoint,
    required this.minioAccessKey,
    required this.minioSecretKey,
    required this.minioBucket,
    required this.googleClientId,
    required this.appleClientId,
    required this.zoneFeedPath,
    this.port = 8080,
    this.accessTokenTtl = const Duration(minutes: 15),
    this.refreshTokenTtl = const Duration(days: 30),
  });

  /// Loads configuration from process environment with dev-friendly defaults.
  ///
  /// In production (`APP_ENV=production`) the insecure development defaults are
  /// rejected: required secrets must be supplied via the environment, otherwise
  /// the server fails fast on startup instead of silently using known-public
  /// credentials.
  factory AppConfig.fromEnvironment() {
    final env = Platform.environment;
    final isProduction =
        (env['APP_ENV'] ?? env['DART_ENV'])?.toLowerCase() == 'production';

    String require(String key, String devDefault, {bool secret = false}) {
      final value = env[key];
      if (isProduction) {
        if (value == null || value.isEmpty || value == devDefault) {
          throw StateError(
            'Missing or insecure value for $key in production. '
            'Set $key to a strong${secret ? ', secret' : ''} value.',
          );
        }
      }
      return value == null || value.isEmpty ? devDefault : value;
    }

    final postgresHost = env['POSTGRES_HOST'];
    final usesPostgresEnv = postgresHost != null && postgresHost.isNotEmpty;

    return AppConfig(
      databaseUrl: usesPostgresEnv
          ? ''
          : require(
              'DATABASE_URL',
              'postgresql://dondevolar:dondevolar@localhost:5432/dondevolar',
            ),
      postgresHost: usesPostgresEnv ? postgresHost : null,
      postgresPort: int.tryParse(env['POSTGRES_PORT'] ?? '') ?? 5432,
      postgresUser: env['POSTGRES_USER'] ?? 'dondevolar',
      postgresPassword: usesPostgresEnv
          ? require('POSTGRES_PASSWORD', 'dondevolar', secret: true)
          : null,
      postgresDatabase: env['POSTGRES_DB'] ?? 'dondevolar',
      redisUrl: env['REDIS_URL'] ?? 'redis://localhost:6379',
      jwtSecret: require('JWT_SECRET', 'dev-secret-change-me', secret: true),
      openAipApiKey: env['OPENAIP_API_KEY'] ?? '',
      photonBaseUrl: env['PHOTON_BASE_URL'] ?? 'http://localhost:2322',
      openMeteoHost: _openMeteoHostFromEnv(env['OPEN_METEO_BASE_URL']),
      weatherCacheDuration: Duration(
        minutes: int.tryParse(env['WEATHER_CACHE_MINUTES'] ?? '') ?? 30,
      ),
      windOmWasmPath: _optionalPath(env['WIND_OM_WASM_PATH']),
      minioEndpoint: env['MINIO_ENDPOINT'] ?? 'localhost:9000',
      minioAccessKey: require('MINIO_ACCESS_KEY', 'minioadmin', secret: true),
      minioSecretKey: require('MINIO_SECRET_KEY', 'minioadmin', secret: true),
      minioBucket: env['MINIO_BUCKET'] ?? 'media',
      googleClientId: env['GOOGLE_CLIENT_ID'] ?? '',
      appleClientId: env['APPLE_CLIENT_ID'] ?? '',
      zoneFeedPath: env['ZONE_FEED_PATH'] ?? 'data/zones.geojson',
      port: int.tryParse(env['PORT'] ?? '') ?? 8080,
    );
  }

  /// Whether [env] opens the routes for accounts, posts and messages.
  ///
  /// The published app only shows the map, so in production they are closed
  /// unless `ACCOUNTS_ENABLED=true`.
  static bool accountsEnabledIn(Map<String, String> env) {
    final setting = env['ACCOUNTS_ENABLED']?.trim().toLowerCase() ?? '';
    if (setting.isNotEmpty) return setting == 'true';
    return (env['APP_ENV'] ?? env['DART_ENV'])?.toLowerCase() != 'production';
  }

  /// PostgreSQL connection URI (local dev). Ignored when [postgresHost] is set.
  final String databaseUrl;

  /// Postgres host when set via `POSTGRES_*` (Docker / Portainer).
  final String? postgresHost;

  /// Postgres port when using [postgresHost].
  final int postgresPort;

  /// Postgres user when using [postgresHost].
  final String postgresUser;

  /// Postgres password when using [postgresHost] (not embedded in a URI).
  final String? postgresPassword;

  /// Postgres database name when using [postgresHost].
  final String postgresDatabase;

  /// Redis connection URI for caching and queues.
  final String redisUrl;

  /// Secret used to sign JWT access tokens.
  final String jwtSecret;

  /// OpenAIP airspace API key (empty skips live airspace during zone ingest).
  final String openAipApiKey;

  /// Base URL for the self-hosted Photon geocoder (no trailing slash).
  final String photonBaseUrl;

  /// Open-Meteo forecast API hostname (default public `api.open-meteo.com`).
  final String openMeteoHost;

  /// In-memory TTL for weather and SMN alert proxy caches.
  final Duration weatherCacheDuration;

  /// Path to `om_reader_wasm.wasm` for gust tile decode (optional).
  final String? windOmWasmPath;

  /// MinIO/S3-compatible object storage host.
  final String minioEndpoint;

  /// MinIO access key.
  final String minioAccessKey;

  /// MinIO secret key.
  final String minioSecretKey;

  /// Default bucket for uploaded media.
  final String minioBucket;

  /// Google OAuth client ID for social sign-in.
  final String googleClientId;

  /// Apple OAuth client ID for social sign-in.
  final String appleClientId;

  /// Filesystem path to the published zone GeoJSON feed.
  final String zoneFeedPath;

  /// HTTP port the Dart Frog server binds to.
  final int port;

  /// Lifetime of issued access tokens.
  final Duration accessTokenTtl;

  /// Lifetime of refresh-token sessions.
  final Duration refreshTokenTtl;

  /// Current API version string exposed to clients.
  static const version = '1.0.0';

  /// Minimum supported client app version.
  static const minClientVersion = '1.0.0';

  static String? _optionalPath(String? raw) {
    final trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _openMeteoHostFromEnv(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return 'api.open-meteo.com';
    final uri = trimmed.contains('://')
        ? Uri.parse(trimmed)
        : Uri(scheme: 'https', host: trimmed);
    return uri.host.isEmpty ? 'api.open-meteo.com' : uri.host;
  }
}

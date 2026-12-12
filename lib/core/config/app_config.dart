import 'package:flutter/foundation.dart';

enum AppEnvironment { development, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.enableLogging,
    required this.showEnvBanner,
    required this.sentryTracesSampleRate,
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    required this.supabaseMediaBucket,
  });

  final AppEnvironment environment;
  final String appName;
  final bool enableLogging;
  final bool showEnvBanner;
  final double sentryTracesSampleRate;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String supabaseMediaBucket;

  static const String _defaultSupabaseUrl =
      'https://boqthqitvtcztqyywjki.supabase.co';
  static const String _defaultSupabaseKey =
      'sb_publishable_db2GRpXyrr5Rs_S8LeaDUg_3Xdy-Z9S';
  static const String _defaultSupabaseBucket = 'media';

  static AppConfig _current = AppConfig.fromEnvironment();

  static AppConfig get current => _current;

  static void initialize(AppConfig config) {
    _current = config;
  }

  bool get isDev => environment == AppEnvironment.development;
  bool get isProd => environment == AppEnvironment.production;
  String get envLabel => isDev ? 'DEV' : 'PROD';
  String get envName => isDev ? 'development' : 'production';

  factory AppConfig.fromEnvironment({
    AppEnvironment defaultEnvironment = AppEnvironment.development,
  }) {
    const rawEnv = String.fromEnvironment('APP_ENV');
    const rawAppName = String.fromEnvironment('APP_NAME');
    const rawEnableLogging = String.fromEnvironment('ENABLE_LOGGING');
    const rawShowEnvBanner = String.fromEnvironment('SHOW_ENV_BANNER');
    const rawSentryRate = String.fromEnvironment('SENTRY_TRACES_SAMPLE_RATE');
    const rawSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
    const rawSupabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const rawSupabaseBucket = String.fromEnvironment('SUPABASE_MEDIA_BUCKET');

    return AppConfig.fromValues(
      rawEnv: rawEnv,
      rawAppName: rawAppName,
      rawEnableLogging: rawEnableLogging,
      rawShowEnvBanner: rawShowEnvBanner,
      rawSentryRate: rawSentryRate,
      rawSupabaseUrl: rawSupabaseUrl,
      rawSupabaseKey: rawSupabaseKey,
      rawSupabaseBucket: rawSupabaseBucket,
      defaultEnvironment: defaultEnvironment,
    );
  }

  factory AppConfig.fromValues({
    String rawEnv = '',
    String rawAppName = '',
    String rawEnableLogging = '',
    String rawShowEnvBanner = '',
    String rawSentryRate = '',
    String rawSupabaseUrl = '',
    String rawSupabaseKey = '',
    String rawSupabaseBucket = '',
    AppEnvironment defaultEnvironment = AppEnvironment.development,
  }) {
    final normalizedEnv = rawEnv.trim().toLowerCase();
    final AppEnvironment env;
    if (normalizedEnv == 'production' || normalizedEnv == 'prod') {
      env = AppEnvironment.production;
    } else if (normalizedEnv == 'development' || normalizedEnv == 'dev') {
      env = AppEnvironment.development;
    } else {
      env = defaultEnvironment;
    }

    final isDevEnv = env == AppEnvironment.development;

    final appName = rawAppName.trim().isNotEmpty
        ? rawAppName.trim()
        : (isDevEnv ? 'VolunteerHub (DEV)' : 'VolunteerHub');

    final enableLogging = _parseBool(rawEnableLogging, fallback: isDevEnv);
    final showEnvBanner = _parseBool(rawShowEnvBanner, fallback: isDevEnv);
    final sentryTracesSampleRate = double.tryParse(rawSentryRate.trim()) ??
        (isDevEnv ? 1.0 : 0.2);

    final supabaseUrl = rawSupabaseUrl.trim().isNotEmpty
        ? rawSupabaseUrl.trim()
        : _defaultSupabaseUrl;
    final supabasePublishableKey = rawSupabaseKey.trim().isNotEmpty
        ? rawSupabaseKey.trim()
        : _defaultSupabaseKey;
    final supabaseMediaBucket = rawSupabaseBucket.trim().isNotEmpty
        ? rawSupabaseBucket.trim()
        : _defaultSupabaseBucket;

    return AppConfig(
      environment: env,
      appName: appName,
      enableLogging: enableLogging,
      showEnvBanner: showEnvBanner,
      sentryTracesSampleRate: sentryTracesSampleRate,
      supabaseUrl: supabaseUrl,
      supabasePublishableKey: supabasePublishableKey,
      supabaseMediaBucket: supabaseMediaBucket,
    );
  }

  static bool _parseBool(String value, {required bool fallback}) {
    final normalized = value.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
    return fallback;
  }

  void log(String message) {
    if (enableLogging) {
      debugPrint('[$envLabel] $message');
    }
  }
}

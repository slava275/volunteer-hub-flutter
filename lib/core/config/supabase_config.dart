import 'app_config.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static String get url => AppConfig.current.supabaseUrl;
  static String get publishableKey => AppConfig.current.supabasePublishableKey;
  static String get mediaBucket => AppConfig.current.supabaseMediaBucket;
}

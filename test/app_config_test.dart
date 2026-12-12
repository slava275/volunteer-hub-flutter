import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volunteerhub/core/config/app_config.dart';
import 'package:volunteerhub/core/widgets/auth_header.dart';

void main() {
  group('AppConfig', () {
    test('loads development configuration values correctly', () {
      final config = AppConfig.fromValues(
        rawEnv: 'development',
        rawAppName: 'VolunteerHub (DEV)',
        rawEnableLogging: 'true',
        rawShowEnvBanner: 'true',
        rawSentryRate: '1.0',
        rawSupabaseUrl: 'https://boqthqitvtcztqyywjki.supabase.co',
        rawSupabaseKey: 'sb_publishable_test',
        rawSupabaseBucket: 'media',
      );

      expect(config.environment, AppEnvironment.development);
      expect(config.isDev, isTrue);
      expect(config.isProd, isFalse);
      expect(config.envLabel, 'DEV');
      expect(config.envName, 'development');
      expect(config.appName, 'VolunteerHub (DEV)');
      expect(config.enableLogging, isTrue);
      expect(config.showEnvBanner, isTrue);
      expect(config.sentryTracesSampleRate, 1.0);
    });

    test('loads production configuration values correctly', () {
      final config = AppConfig.fromValues(
        rawEnv: 'production',
        rawAppName: 'VolunteerHub',
        rawEnableLogging: 'false',
        rawShowEnvBanner: 'false',
        rawSentryRate: '0.2',
        rawSupabaseUrl: 'https://boqthqitvtcztqyywjki.supabase.co',
        rawSupabaseKey: 'sb_publishable_test',
        rawSupabaseBucket: 'media',
      );

      expect(config.environment, AppEnvironment.production);
      expect(config.isDev, isFalse);
      expect(config.isProd, isTrue);
      expect(config.envLabel, 'PROD');
      expect(config.envName, 'production');
      expect(config.appName, 'VolunteerHub');
      expect(config.enableLogging, isFalse);
      expect(config.showEnvBanner, isFalse);
      expect(config.sentryTracesSampleRate, 0.2);
    });

    test('falls back to defaultEnvironment when APP_ENV is omitted', () {
      final prodConfig = AppConfig.fromValues(
        defaultEnvironment: AppEnvironment.production,
      );
      expect(prodConfig.isProd, isTrue);
      expect(prodConfig.appName, 'VolunteerHub');
      expect(prodConfig.enableLogging, isFalse);
      expect(prodConfig.showEnvBanner, isFalse);

      final devConfig = AppConfig.fromValues(
        defaultEnvironment: AppEnvironment.development,
      );
      expect(devConfig.isDev, isTrue);
      expect(devConfig.appName, 'VolunteerHub (DEV)');
      expect(devConfig.enableLogging, isTrue);
      expect(devConfig.showEnvBanner, isTrue);
    });
  });

  group('AuthHeader environment indicator', () {
    testWidgets('shows DEV badge in development mode', (tester) async {
      AppConfig.initialize(
        AppConfig.fromValues(defaultEnvironment: AppEnvironment.development),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AuthHeader(
              overline: 'VOLUNTEERHUB',
              title: 'Вхід',
              subtitle: 'Авторизація',
            ),
          ),
        ),
      );

      expect(find.text('DEV • Логування увімкнено'), findsOneWidget);
    });

    testWidgets('hides DEV badge in production mode', (tester) async {
      AppConfig.initialize(
        AppConfig.fromValues(defaultEnvironment: AppEnvironment.production),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AuthHeader(
              overline: 'VOLUNTEERHUB',
              title: 'Вхід',
              subtitle: 'Авторизація',
            ),
          ),
        ),
      );

      expect(find.text('DEV • Логування увімкнено'), findsNothing);
    });
  });
}

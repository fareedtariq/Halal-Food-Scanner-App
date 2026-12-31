import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();

  static const _fallbackApiBaseUrl = 'http://10.0.2.2:3000/api/v1';
  static bool _loaded = false;

  static String get apiBaseUrl {
    final configured = _loaded ? dotenv.env['APP_API_BASE_URL']?.trim() : null;
    return configured == null || configured.isEmpty
        ? _fallbackApiBaseUrl
        : configured.replaceFirst(RegExp(r'/$'), '');
  }

  static String get openFoodFactsContactEmail =>
      _loaded ? dotenv.env['OPENFOODFACTS_CONTACT_EMAIL']?.trim() ?? '' : '';

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
    _loaded = true;
  }
}

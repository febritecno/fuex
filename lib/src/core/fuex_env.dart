/// FuexEnv — Built-in environment / flavor management.
///
/// Reads `.env.dev` or `.env.production` based on the active flavor,
/// and exposes all key-value pairs via `FuexEnv.get('KEY')`.
///
/// ```dart
/// // In main.dart
/// await FuexEnv.init(flavor: Flavor.dev);
///
/// // Anywhere in the app
/// final apiUrl = FuexEnv.get('API_URL');
/// final isDebug = FuexEnv.isDev;
/// ```
library fuex.env;

import 'package:flutter/services.dart' show rootBundle;

enum Flavor { dev, production }

class FuexEnv {
  FuexEnv._();

  static Flavor _flavor = Flavor.dev;
  static final Map<String, String> _vars = {};

  /// Current active flavor.
  static Flavor get flavor => _flavor;

  /// Whether the app is running in development mode.
  static bool get isDev => _flavor == Flavor.dev;

  /// Whether the app is running in production mode.
  static bool get isProduction => _flavor == Flavor.production;

  /// Initialize the environment by loading the appropriate `.env.*` file.
  ///
  /// The file must be declared in `pubspec.yaml` under `flutter > assets`:
  /// ```yaml
  /// flutter:
  ///   assets:
  ///     - .env.dev
  ///     - .env.production
  /// ```
  static Future<void> init({Flavor flavor = Flavor.dev}) async {
    _flavor = flavor;
    _vars.clear();

    final fileName = flavor == Flavor.dev ? '.env.dev' : '.env.production';

    try {
      final content = await rootBundle.loadString(fileName);
      for (final line in content.split('\n')) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
        final eqIndex = trimmed.indexOf('=');
        if (eqIndex == -1) continue;
        final key = trimmed.substring(0, eqIndex).trim();
        final value = trimmed.substring(eqIndex + 1).trim();
        _vars[key] = value;
      }
    } catch (_) {
      // File not found — silent fallback to empty env
    }
  }

  /// Get an environment variable by key.
  static String get(String key, {String defaultValue = ''}) {
    return _vars[key] ?? defaultValue;
  }

  /// Get all loaded environment variables.
  static Map<String, String> get all => Map.unmodifiable(_vars);
}

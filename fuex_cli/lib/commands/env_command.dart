import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class EnvCommand extends Command<void> {
  @override
  final String name = 'env';

  @override
  final String description = 'Scaffolds environment flavor files (.env.dev, .env.production, .env.example).';

  @override
  void run() {
    final rootDir = Directory.current.path;

    // 1. .env.example
    _writeIfNotExists(
      p.join(rootDir, '.env.example'),
      '''# ─── Fuex Environment Config ───
# Copy this file to .env.dev and .env.production

APP_NAME=MyApp
API_URL=https://api.example.com
API_KEY=your_api_key_here

# Feature Flags
ENABLE_ANALYTICS=false
ENABLE_LOGGING=true

# Optional
SENTRY_DSN=
GOOGLE_MAPS_KEY=
''',
    );

    // 2. .env.dev
    _writeIfNotExists(
      p.join(rootDir, '.env.dev'),
      '''# ─── Development Environment ───
APP_NAME=MyApp (Dev)
API_URL=http://localhost:8080
API_KEY=dev_api_key

ENABLE_ANALYTICS=false
ENABLE_LOGGING=true
''',
    );

    // 3. .env.production
    _writeIfNotExists(
      p.join(rootDir, '.env.production'),
      '''# ─── Production Environment ───
APP_NAME=MyApp
API_URL=https://api.myapp.com
API_KEY=REPLACE_WITH_REAL_KEY

ENABLE_ANALYTICS=true
ENABLE_LOGGING=false
''',
    );

    // 4. Add .env.* to .gitignore if exists
    final gitignore = File(p.join(rootDir, '.gitignore'));
    if (gitignore.existsSync()) {
      final content = gitignore.readAsStringSync();
      if (!content.contains('.env.dev')) {
        gitignore.writeAsStringSync(
          '\n# Fuex Environment Files\n.env.dev\n.env.production\n',
          mode: FileMode.append,
        );
        stdout.writeln('   Updated .gitignore (added .env.dev, .env.production)');
      }
    }

    // 5. Remind about pubspec.yaml assets
    stdout.writeln('');
    stdout.writeln('✅ Environment files generated successfully!');
    stdout.writeln('   - .env.example (template for team)');
    stdout.writeln('   - .env.dev (development config)');
    stdout.writeln('   - .env.production (production config)');
    stdout.writeln('');
    stdout.writeln('💡 Don\'t forget to register the env files as Flutter assets in pubspec.yaml:');
    stdout.writeln('');
    stdout.writeln('   flutter:');
    stdout.writeln('     assets:');
    stdout.writeln('       - .env.dev');
    stdout.writeln('       - .env.production');
    stdout.writeln('');
    stdout.writeln('   Then in main.dart:');
    stdout.writeln('');
    stdout.writeln('   await FuexEnv.init(flavor: Flavor.dev);');
    stdout.writeln('   final apiUrl = FuexEnv.get(\'API_URL\');');
  }

  void _writeIfNotExists(String path, String content) {
    final file = File(path);
    if (file.existsSync()) {
      stdout.writeln('   ⚠️  Skipped ${p.basename(path)} (already exists)');
      return;
    }
    file.writeAsStringSync(content);
    stdout.writeln('   Created ${p.basename(path)}');
  }
}

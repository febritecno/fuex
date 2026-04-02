import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import '../generators/route_generator.dart';
import '../generators/schema_generator.dart';

class InitCommand extends Command<void> {
  @override
  final String name = 'init';

  @override
  final String description =
      'Scaffolds a Fuex-ready boilerplate structure in the current Flutter project.';

  InitCommand() {
    argParser
      ..addFlag(
        'force',
        abbr: 'f',
        help: 'Overwrite existing files (be careful).',
        defaultsTo: false,
      )
      ..addFlag(
        'generate',
        abbr: 'g',
        help: 'Run code generation after scaffolding.',
        defaultsTo: true,
      );
  }

  @override
  Future<void> run() async {
    final rootDir = Directory.current.path;
    final force = argResults!['force'] as bool;
    final shouldGenerate = argResults!['generate'] as bool;

    final pubspec = File(p.join(rootDir, 'pubspec.yaml'));
    if (!pubspec.existsSync()) {
      stdout.writeln('Error: pubspec.yaml not found in current directory.');
      stdout.writeln('Run this inside a Flutter project (or create one first):');
      stdout.writeln('  flutter create .');
      exit(1);
    }

    _ensureDir(p.join(rootDir, 'lib', 'app'));
    _ensureDir(p.join(rootDir, 'lib', 'core', 'services'));
    _ensureDir(p.join(rootDir, 'lib', 'core', 'widgets'));
    _ensureDir(p.join(rootDir, 'lib', 'data', 'repositories'));
    _ensureDir(p.join(rootDir, 'lib', 'data', 'schemas'));
    _ensureDir(p.join(rootDir, 'lib', 'generated', 'routes'));
    _ensureDir(p.join(rootDir, 'lib', 'generated', 'models'));

    _writeFile(
      path: p.join(rootDir, 'lib', 'app', 'controller.dart'),
      content: _rootController(),
      force: force,
      label: 'lib/app/controller.dart',
    );

    _writeFile(
      path: p.join(rootDir, 'lib', 'app', 'binding.dart'),
      content: _rootBinding(),
      force: force,
      label: 'lib/app/binding.dart',
    );

    _writeFile(
      path: p.join(rootDir, 'lib', 'app', 'page.dart'),
      content: _rootPage(),
      force: force,
      label: 'lib/app/page.dart',
    );

    _writeFile(
      path: p.join(rootDir, 'lib', 'main.dart'),
      content: _mainDart(),
      force: force,
      label: 'lib/main.dart',
    );

    _writeFile(
      path: p.join(rootDir, '.env.example'),
      content: _envExample(),
      force: force,
      label: '.env.example',
    );
    _writeFile(
      path: p.join(rootDir, '.env.dev'),
      content: _envDev(),
      force: force,
      label: '.env.dev',
    );
    _writeFile(
      path: p.join(rootDir, '.env.production'),
      content: _envProd(),
      force: force,
      label: '.env.production',
    );

    _updateGitignore(rootDir);

    if (shouldGenerate) {
      stdout.writeln('');
      stdout.writeln('⚡ Running code generation...');
      try {
        await RouteGenerator(rootDir).generate();
        await SchemaGenerator(rootDir).generate();
        stdout.writeln('✅ Boilerplate ready.');
      } catch (e) {
        stdout.writeln('⚠️  Generation warning: $e');
      }
    } else {
      stdout.writeln('');
      stdout.writeln('✅ Boilerplate created. Next: run `fuex generate`.');
    }
  }

  void _ensureDir(String dirPath) {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) dir.createSync(recursive: true);
  }

  void _writeFile({
    required String path,
    required String content,
    required bool force,
    required String label,
  }) {
    final file = File(path);
    if (file.existsSync() && !force) {
      stdout.writeln('   ⚠️  Skipped $label (already exists)');
      return;
    }
    file.createSync(recursive: true);
    file.writeAsStringSync(content);
    stdout.writeln('   Created $label');
  }

  void _updateGitignore(String rootDir) {
    final gitignore = File(p.join(rootDir, '.gitignore'));
    if (!gitignore.existsSync()) return;

    final content = gitignore.readAsStringSync();
    final addition = '\n# Fuex Environment Files\n.env.dev\n.env.production\n';
    if (content.contains('.env.dev') || content.contains('.env.production')) return;

    gitignore.writeAsStringSync(addition, mode: FileMode.append);
    stdout.writeln('   Updated .gitignore (added .env.*)');
  }

  String _rootController() => '''import 'package:fuex/fuex.dart';

class AppController implements FuexDisposable {
  final count = 0.obs;

  void increment() => count.value++;

  @override
  void onDispose() {}
}
''';

  String _rootBinding() => '''import 'package:fuex/fuex.dart';
import 'controller.dart';

class AppBinding implements FuexBinding {
  @override
  void dependencies() {
    Fuex.put(AppController());
  }
}
''';

  String _rootPage() => '''import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';

import 'controller.dart';

class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Fuex.find<AppController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Fuex')),
      body: Center(
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Count: \${c.count.value}', style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: c.increment,
                child: const Text('Increment'),
              ),
              const SizedBox(height: 24),
              const Text('Next: run `fuex page dashboard` to add routes.'),
            ],
          ),
        ),
      ),
    );
  }
}
''';

  String _mainDart() => '''import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';

import 'generated/routes/app_routes.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Optional env support (requires .env.* as assets in pubspec.yaml)
  // await FuexEnv.init(flavor: Flavor.dev);

  runApp(
    FuexApp(
      initialPath: '/',
      routes: appRoutes,
    ),
  );
}
''';

  String _envExample() => '''# ─── Fuex Environment Config ───
# Copy this file to .env.dev and .env.production

APP_NAME=MyApp
API_URL=https://api.example.com
API_KEY=your_api_key_here
''';

  String _envDev() => '''# ─── Development Environment ───
APP_NAME=MyApp (Dev)
API_URL=http://localhost:8080
API_KEY=dev_api_key
''';

  String _envProd() => '''# ─── Production Environment ───
APP_NAME=MyApp
API_URL=https://api.myapp.com
API_KEY=REPLACE_WITH_REAL_KEY
''';
}


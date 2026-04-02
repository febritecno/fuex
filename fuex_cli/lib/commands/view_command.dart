import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class ViewCommand extends Command<void> {
  @override
  final String name = 'view';

  @override
  final String description =
      'Scaffolds multi-device view files for a page (mobile, tablet, desktop, tv).';

  ViewCommand() {
    argParser
      ..addFlag('desktop', abbr: 'd', help: 'Include desktop view', defaultsTo: false)
      ..addFlag('tv', abbr: 't', help: 'Include TV view', defaultsTo: false);
  }

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a page path. Example: fuex view dashboard');
      stdout.writeln('  Options:');
      stdout.writeln('    -d, --desktop   Include desktop view');
      stdout.writeln('    -t, --tv        Include TV view');
      exit(1);
    }

    final pagePath = argResults!.rest.first;
    final segments = pagePath.split('/');
    final rawName = segments.last;
    final className = _toPascalCase(rawName);
    final includeDesktop = argResults!['desktop'] as bool;
    final includeTv = argResults!['tv'] as bool;

    final currentDir = Directory.current.path;
    final targetDir = Directory(p.join(currentDir, 'lib', 'app', pagePath));
    if (!targetDir.existsSync()) targetDir.createSync(recursive: true);

    // Always generate mobile + tablet
    _writeView(targetDir, 'mobile_view', className, 'Mobile');
    _writeView(targetDir, 'tablet_view', className, 'Tablet');
    if (includeDesktop) _writeView(targetDir, 'desktop_view', className, 'Desktop');
    if (includeTv) _writeView(targetDir, 'tv_view', className, 'Tv');

    // Generate the main page.dart that wires AdaptiveLayout
    _writePage(targetDir, className, pagePath, includeDesktop: includeDesktop, includeTv: includeTv);

    // Generate controller
    _writeController(targetDir, className, pagePath);

    // Generate binding
    _writeBinding(targetDir, className, pagePath);

    stdout.writeln('');
    stdout.writeln('✅ Multi-view page "$pagePath" generated successfully!');
    stdout.writeln('   Files created:');
    stdout.writeln('   - $pagePath/page.dart (AdaptiveLayout wired)');
    stdout.writeln('   - $pagePath/controller.dart');
    stdout.writeln('   - $pagePath/binding.dart');
    stdout.writeln('   - $pagePath/mobile_view.dart');
    stdout.writeln('   - $pagePath/tablet_view.dart');
    if (includeDesktop) stdout.writeln('   - $pagePath/desktop_view.dart');
    if (includeTv) stdout.writeln('   - $pagePath/tv_view.dart');
  }

  void _writeView(Directory dir, String fileName, String className, String deviceLabel) {
    final file = File(p.join(dir.path, '$fileName.dart'));
    if (file.existsSync()) {
      stdout.writeln('⚠️  Skipped $fileName.dart (already exists)');
      return;
    }
    file.writeAsStringSync('''import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class ${className}${deviceLabel}View extends StatelessWidget {
  const ${className}${deviceLabel}View({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<${className}Controller>();

    return Scaffold(
      appBar: AppBar(title: const Text('$className - $deviceLabel')),
      body: Center(
        child: Text(
          '$className $deviceLabel View',
          style: TextStyle(fontSize: 18.sp),
        ),
      ),
    );
  }
}
''');
    stdout.writeln('   Created $fileName.dart');
  }

  void _writePage(Directory dir, String className, String pagePath,
      {required bool includeDesktop, required bool includeTv}) {
    final file = File(p.join(dir.path, 'page.dart'));
    if (file.existsSync()) {
      stdout.writeln('⚠️  Skipped page.dart (already exists)');
      return;
    }

    final imports = StringBuffer();
    imports.writeln("import 'package:flutter/material.dart';");
    imports.writeln("import 'package:fuex/fuex.dart';");
    imports.writeln("import 'mobile_view.dart';");
    imports.writeln("import 'tablet_view.dart';");
    if (includeDesktop) imports.writeln("import 'desktop_view.dart';");
    if (includeTv) imports.writeln("import 'tv_view.dart';");

    final adaptive = StringBuffer();
    adaptive.writeln('      mobile: const ${className}MobileView(),');
    adaptive.writeln('      tablet: const ${className}TabletView(),');
    if (includeDesktop) adaptive.writeln('      desktop: const ${className}DesktopView(),');
    if (includeTv) adaptive.writeln('      tv: const ${className}TvView(),');

    file.writeAsStringSync('''${imports.toString()}
class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveLayout(
${adaptive.toString().trimRight()}
    );
  }
}
''');
    stdout.writeln('   Created page.dart (AdaptiveLayout)');
  }

  void _writeController(Directory dir, String className, String pagePath) {
    final file = File(p.join(dir.path, 'controller.dart'));
    if (file.existsSync()) {
      stdout.writeln('⚠️  Skipped controller.dart (already exists)');
      return;
    }
    file.writeAsStringSync('''import 'package:fuex/fuex.dart';

class ${className}Controller implements FuexDisposable {

  @override
  void onDispose() {
    // Clean up logic here
  }
}
''');
    stdout.writeln('   Created controller.dart');
  }

  void _writeBinding(Directory dir, String className, String pagePath) {
    final file = File(p.join(dir.path, 'binding.dart'));
    if (file.existsSync()) {
      stdout.writeln('⚠️  Skipped binding.dart (already exists)');
      return;
    }
    file.writeAsStringSync('''import 'package:fuex/fuex.dart';
import 'controller.dart';

class ${className}Binding implements FuexBinding {
  @override
  void dependencies() {
    Fuex.put(${className}Controller());
  }
}
''');
    stdout.writeln('   Created binding.dart');
  }

  String _toPascalCase(String text) {
    if (text.isEmpty) return text;
    final parts = text.replaceAll(RegExp(r'[^a-zA-Z0-9]'), ' ').split(' ');
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join('');
  }
}

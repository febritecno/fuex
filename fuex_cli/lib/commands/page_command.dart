import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class PageCommand extends Command<void> {
  @override
  final String name = 'page';

  @override
  final String description = 'Scaffolds a new page folder with controller, binding, and UI page.';

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a page name. Example: fuex page dashboard/profile');
      exit(1);
    }

    final pagePath = argResults!.rest.first;
    final segments = pagePath.split('/');
    final rawName = segments.last;
    
    // Create PascalCase version e.g. user_profile -> UserProfile
    final className = _toPascalCase(rawName);

    // Target directory
    final currentDir = Directory.current.path;
    final targetDir = Directory(p.join(currentDir, 'lib', 'app', pagePath));

    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    // 1. Scaffold Controller
    final controllerFile = File(p.join(targetDir.path, 'controller.dart'));
    if (!controllerFile.existsSync()) {
      controllerFile.writeAsStringSync('''import 'package:fuex/fuex.dart';

class \${className}Controller implements FuexDisposable {

  @override
  void onDispose() {
    // Clean up logic here
  }
}
''');
      stdout.writeln('Created $pagePath/controller.dart');
    }

    // 2. Scaffold Binding
    final bindingFile = File(p.join(targetDir.path, 'binding.dart'));
    if (!bindingFile.existsSync()) {
      bindingFile.writeAsStringSync('''import 'package:fuex/fuex.dart';
import 'controller.dart';

class \${className}Binding implements FuexBinding {
  @override
  void dependencies() {
    Fuex.put(\${className}Controller());
  }
}
''');
      stdout.writeln('Created $pagePath/binding.dart');
    }

    // 3. Scaffold Page
    final pageFile = File(p.join(targetDir.path, 'page.dart'));
    if (!pageFile.existsSync()) {
      pageFile.writeAsStringSync('''import 'package:flutter/material.dart';
import 'package:fuex/fuex.dart';
import 'controller.dart';

class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Fuex.find<\${className}Controller>();

    return Scaffold(
      appBar: AppBar(title: const Text('\$className')),
      body: const Center(
        child: Text('\$className Works!'),
      ),
    );
  }
}
''');
      stdout.writeln('Created $pagePath/page.dart');
    }

    stdout.writeln('✅ Page scaffold "$pagePath" generated successfully.');
  }

  String _toPascalCase(String text) {
    if (text.isEmpty) return text;
    // Replace all non-alphanumeric chars (like -, /, _) with a space, then split, capitalize and join.
    final parts = text.replaceAll(RegExp(r'[^a-zA-Z0-9]'), ' ').split(' ');
    return parts
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join('');
  }
}

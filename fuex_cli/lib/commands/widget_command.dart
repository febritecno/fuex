import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class WidgetCommand extends Command<void> {
  @override
  final String name = 'widget';

  @override
  final String description = 'Scaffolds a new Reusable UI Widget component.';

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a widget name. Example: fuex widget primary_button');
      exit(1);
    }

    final fileName = argResults!.rest.first;
    final className = _toPascalCase(fileName);

    final targetDir = Directory(p.join(Directory.current.path, 'lib', 'core', 'widgets'));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final file = File(p.join(targetDir.path, '\$fileName.dart'));
    if (file.existsSync()) {
      stdout.writeln('Error: \$fileName.dart already exists.');
      exit(1);
    }

    file.writeAsStringSync('''import 'package:flutter/material.dart';

class \$className extends StatelessWidget {
  const \$className({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: const Text('\$className'),
    );
  }
}
''');

    stdout.writeln('✅ Widget scaffold "\$className" generated at lib/core/widgets/\$fileName.dart');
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

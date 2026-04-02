import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class SchemaCommand extends Command<void> {
  @override
  final String name = 'schema';

  @override
  final String description = 'Scaffolds a new JSON Schema blueprint for automatic Data Model generation.';

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a schema name. Example: fuex schema user');
      exit(1);
    }

    final fileName = argResults!.rest.first;
    final className = _toPascalCase(fileName);
    
    final targetDir = Directory(p.join(Directory.current.path, 'lib', 'data', 'schemas'));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final file = File(p.join(targetDir.path, '$fileName.json'));
    if (file.existsSync()) {
      stdout.writeln('Error: $fileName.json already exists.');
      exit(1);
    }

    file.writeAsStringSync('''{
  "name": "$className",
  "fields": {
    "id": {"type": "String", "required": false},
    "name": {"type": "String", "required": true, "rules": {"minLength": 3}},
    "email": {"type": "String", "required": true, "rules": {"isEmail": true}},
    "isActive": {"type": "bool", "required": false}
  }
}
''');

    stdout.writeln('✅ Schema scaffold "$fileName.json" generated at lib/data/schemas/$fileName.json');
    stdout.writeln('💡 Run `fuex generate` (or let `fuex watch` run) to compile this JSON into a Dart model!');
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

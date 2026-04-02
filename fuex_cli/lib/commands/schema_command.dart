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
    
    final targetDir = Directory(p.join(Directory.current.path, 'lib', 'data', 'schemas'));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final file = File(p.join(targetDir.path, '\$fileName.json'));
    if (file.existsSync()) {
      stdout.writeln('Error: \$fileName.json already exists.');
      exit(1);
    }

    file.writeAsStringSync('''{
  "id": "String?",
  "name": "String",
  "email": "String",
  "isActive": "bool?",
  "rules": {
    "email": {
      "isEmail": true,
      "isRequired": true
    },
    "name": {
      "minLength": 3
    }
  }
}
''');

    stdout.writeln('✅ Schema scaffold "\$fileName.json" generated at lib/data/schemas/\$fileName.json');
    stdout.writeln('💡 Run `fuex generate` (or let `fuex watch` run) to compile this JSON into a Dart model!');
  }
}

import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class ServiceCommand extends Command<void> {
  @override
  final String name = 'service';

  @override
  final String description = 'Scaffolds a new Global Service class.';

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a service name. Example: fuex service network');
      exit(1);
    }

    final rawName = argResults!.rest.first;
    
    final fileName = rawName.endsWith('_service') ? rawName : '\${rawName}_service';
    final className = _toPascalCase(fileName);

    final targetDir = Directory(p.join(Directory.current.path, 'lib', 'core', 'services'));
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }

    final file = File(p.join(targetDir.path, '\$fileName.dart'));
    if (file.existsSync()) {
      stdout.writeln('Error: \$fileName.dart already exists.');
      exit(1);
    }

    file.writeAsStringSync('''import 'package:fuex/fuex.dart';

class \$className implements FuexDisposable {
  
  void init() {
    // Initialization logic
  }

  @override
  void onDispose() {
    // Clean up when the app terminates or service is deleted
  }
}
''');

    stdout.writeln('✅ Service scaffold "\$className" generated at lib/core/services/\$fileName.dart');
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

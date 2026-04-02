import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

class RepositoryCommand extends Command<void> {
  @override
  final String name = 'repo';

  @override
  final String description = 'Scaffolds a Data Repository pre-wired to the Built-in FuexNetwork.';

  @override
  void run() {
    if (argResults!.rest.isEmpty) {
      stdout.writeln('Please provide a repository name. Example: fuex repo user');
      exit(1);
    }

    final rawName = argResults!.rest.first;
    final fileName = rawName.endsWith('_repository') ? rawName : '\${rawName}_repository';
    final className = _toPascalCase(fileName);

    final targetDir = Directory(p.join(Directory.current.path, 'lib', 'data', 'repositories'));
    if (!targetDir.existsSync()) targetDir.createSync(recursive: true);

    final file = File(p.join(targetDir.path, '\$fileName.dart'));
    if (file.existsSync()) {
      stdout.writeln('Error: \$fileName.dart already exists.');
      exit(1);
    }

    file.writeAsStringSync('''import 'package:fuex/fuex.dart';

class \$className {
  final _api = Fuex.find<FuexNetwork>();

  // Future<dynamic> fetchSomething() async {
  //   final res = await _api.get('/path');
  //   return res.data;
  // }
}
''');

    stdout.writeln('✅ Repository scaffold "\$className" generated at lib/data/repositories/\$fileName.dart');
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

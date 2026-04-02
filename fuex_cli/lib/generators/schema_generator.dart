import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;

class SchemaGenerator {
  final String rootDir;
  SchemaGenerator(this.rootDir);

  Future<void> generate() async {
    final schemaDir = Directory(p.join(rootDir, 'lib', 'data', 'schemas'));
    if (!schemaDir.existsSync()) {
      stdout.writeln('Warning: lib/data/schemas not found. Skipping schema generation.');
      return;
    }

    final outDir = Directory(p.join(rootDir, 'lib', 'generated', 'models'));
    if (!outDir.existsSync()) {
      outDir.createSync(recursive: true);
    }

    final files = schemaDir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'));

    for (final file in files) {
      _generateModelFromFile(file, outDir);
    }
    stdout.writeln('✅ Generated models from schemas');
  }

  void _generateModelFromFile(File file, Directory outDir) {
    try {
      final content = file.readAsStringSync();
      final Map<String, dynamic> jsonSchema = json.decode(content);

      final className = jsonSchema['name'] as String;
      final fields = jsonSchema['fields'] as Map<String, dynamic>;

      final snakeName = StringBuffer();
      for (int i = 0; i < className.length; i++) {
        if (i > 0 && className[i].toUpperCase() == className[i]) {
          snakeName.write('_');
        }
        snakeName.write(className[i].toLowerCase());
      }

      final outFile = File(p.join(outDir.path, '${snakeName.toString()}.g.dart'));
      final buffer = StringBuffer();

      buffer.writeln('// GENERATED CODE - DO NOT MODIFY BY HAND');
      buffer.writeln();
      buffer.writeln("import 'package:fuex/fuex.dart';");
      buffer.writeln();

      buffer.writeln('class $className extends FuexSchema {');
      
      // Constructor
      buffer.writeln('  const $className({');
      fields.forEach((name, props) {
        final isReq = props['required'] == true;
        buffer.writeln('    ${isReq ? 'required ' : ''}this.$name,');
      });
      buffer.writeln('  });');
      buffer.writeln();

      // Fields
      fields.forEach((name, props) {
        final type = props['type'] as String;
        final isReq = props['required'] == true;
        buffer.writeln('  final $type${isReq ? '' : '?'} $name;');
      });
      buffer.writeln();

      // Validation
      buffer.writeln('  @override');
      buffer.writeln('  ValidationResult validate() {');
      buffer.writeln('    final errors = <String, String>{};');
      
      fields.forEach((name, props) {
        final rules = props['rules'] as Map<String, dynamic>?;
        if (rules != null || props['required'] == true) {
          buffer.write("    FieldValidator('$name', $name)");
          if (props['required'] == true) {
            buffer.write('.required()');
          }
          if (rules != null) {
            if (rules['isEmail'] == true) buffer.write('.isEmail()');
            if (rules['minLength'] != null) buffer.write('.minLength(${rules['minLength']})');
            if (rules['maxLength'] != null) buffer.write('.maxLength(${rules['maxLength']})');
            if (rules['isNumeric'] == true) buffer.write('.isNumeric()');
          }
          buffer.writeln('.validate()?.let((e) => errors[\'$name\'] = e);');
        }
      });
      
      buffer.writeln('    return errors.isEmpty ? ValidationResult.valid() : ValidationResult.invalid(errors);');
      buffer.writeln('  }');
      buffer.writeln();

      // toJson
      buffer.writeln('  @override');
      buffer.writeln('  Map<String, dynamic> toJson() => {');
      fields.forEach((name, props) {
        buffer.writeln("    '$name': $name,");
      });
      buffer.writeln('  };');

      buffer.writeln('}');

      outFile.writeAsStringSync(buffer.toString());
    } catch (e) {
      stdout.writeln('Error parsing schema ${file.path}: $e');
    }
  }
}

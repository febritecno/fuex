import 'package:args/command_runner.dart';
import '../generators/route_generator.dart';
import '../generators/schema_generator.dart';
import 'dart:io';

class GenerateCommand extends Command<void> {
  @override
  final name = 'generate';

  @override
  final description = 'Generates routes and models from schemas.';

  @override
  Future<void> run() async {
    final currentDir = Directory.current.path;
    
    stdout.writeln('🚀 Fuex Code Generation Started...');
    
    // Generate Routes
    final routeGen = RouteGenerator(currentDir);
    await routeGen.generate();
    
    // Generate Models
    final schemaGen = SchemaGenerator(currentDir);
    await schemaGen.generate();
    
    stdout.writeln('✅ Generation Complete!');
  }
}

import 'package:args/command_runner.dart';
import 'package:watcher/watcher.dart';
import 'dart:io';
import '../generators/route_generator.dart';
import '../generators/schema_generator.dart';

class WatchCommand extends Command<void> {
  @override
  final name = 'watch';

  @override
  final description = 'Watches for file changes, auto-generates code, and launches DevTools.';

  WatchCommand() {
    argParser.addFlag('devtools', help: 'Open Dart DevTools & Network Monitor in browser', defaultsTo: false);
  }

  @override
  Future<void> run() async {
    final currentDir = Directory.current.path;
    final libAppStr = '$currentDir/lib/app';
    final schemasStr = '$currentDir/lib/data/schemas';
    final openDevtools = argResults!['devtools'] as bool;

    // Initial generation pass
    stdout.writeln('⚡ Running initial code generation...');
    try {
      await RouteGenerator(currentDir).generate();
      await SchemaGenerator(currentDir).generate();
      stdout.writeln('✅ Initial code generation complete.');
    } catch (e) {
      stdout.writeln('⚠️  Code generation warning: $e');
    }

    stdout.writeln('');
    stdout.writeln('👀 Watching for route and schema changes...');

    // Launch DevTools only if --devtools flag is passed
    if (openDevtools) {
      stdout.writeln('🔍 Launching Dart DevTools (Network Monitor included)...');
      Process.start('dart', ['devtools'], workingDirectory: currentDir, mode: ProcessStartMode.detached).catchError((_) {
        stdout.writeln('⚠️  Could not auto-launch DevTools. Run manually: dart devtools');
        return Process.start('echo', ['devtools-skipped']);
      });
    }

    final watcher = DirectoryWatcher(currentDir);
    watcher.events.listen((event) async {
      // Ignore generated folder to prevent infinite loop
      if (event.path.contains('/lib/generated/')) return;

      if (event.path.startsWith(libAppStr)) {
        stdout.writeln('🔄 Route change detected: ${event.path}');
        await RouteGenerator(currentDir).generate();
      } else if (event.path.startsWith(schemasStr) && event.path.endsWith('.json')) {
        stdout.writeln('🔄 Schema change detected: ${event.path}');
        await SchemaGenerator(currentDir).generate();
      }
    });

    // Keep process alive
    await ProcessSignal.sigint.watch().first;
  }
}

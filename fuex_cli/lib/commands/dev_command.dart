import 'dart:io';
import 'package:args/command_runner.dart';
import '../generators/route_generator.dart';
import '../generators/schema_generator.dart';

class DevCommand extends Command<void> {
  @override
  final String name = 'dev';

  @override
  final String description =
      'Runs Flutter in dev mode with auto code-gen, DevTools, and Network Monitor.';

  DevCommand() {
    argParser
      ..addOption('flavor', abbr: 'f', defaultsTo: 'dev', help: 'Environment flavor (dev / production)')
      ..addOption('device', abbr: 'd', defaultsTo: 'chrome', help: 'Target device (chrome, macos, etc)')
      ..addFlag('devtools', help: 'Open Dart DevTools & Network Monitor in browser', defaultsTo: false);
  }

  @override
  Future<void> run() async {
    final currentDir = Directory.current.path;
    final flavorArg = argResults!['flavor'] as String;
    final device = argResults!['device'] as String;
    final openDevtools = argResults!['devtools'] as bool;

    stdout.writeln('');
    stdout.writeln('🚀 Fuex Dev Server');
    stdout.writeln('   Flavor:  $flavorArg');
    stdout.writeln('   Device:  $device');
    stdout.writeln('   DevTools: ${openDevtools ? "enabled" : "disabled (use --devtools to open)"}');
    stdout.writeln('');

    // Step 1: Auto-generate routes & schemas before launching
    stdout.writeln('⚡ Running code generation...');
    try {
      await RouteGenerator(currentDir).generate();
      await SchemaGenerator(currentDir).generate();
      stdout.writeln('✅ Code generation complete.');
    } catch (e) {
      stdout.writeln('⚠️  Code generation warning: $e');
    }

    // Step 2: Build dart-defines for flavor
    final dartDefines = [
      '--dart-define=FUEX_FLAVOR=$flavorArg',
      '--dart-define=FUEX_ENV_FILE=.env.$flavorArg',
    ];

    // Step 3: Construct flutter run command
    final flutterArgs = [
      'run',
      '-d', device,
      ...dartDefines,
    ];

    stdout.writeln('');
    stdout.writeln('🔧 Running: flutter ${flutterArgs.join(" ")}');
    stdout.writeln('');

    // Step 4: Launch Flutter run
    final flutterProcess = await Process.start(
      'flutter',
      flutterArgs,
      workingDirectory: currentDir,
      mode: ProcessStartMode.inheritStdio,
    );

    // Step 5: Open Dart DevTools only if --devtools flag is passed
    if (openDevtools) {
      // Wait a few seconds for Flutter to boot
      Future.delayed(const Duration(seconds: 8), () async {
        stdout.writeln('');
        stdout.writeln('🔍 Launching Dart DevTools (Network Monitor included)...');
        try {
          await Process.run('dart', ['devtools'], workingDirectory: currentDir);
        } catch (_) {
          stdout.writeln('⚠️  Could not auto-launch DevTools. Run manually: dart devtools');
        }
      });
    }

    await flutterProcess.exitCode;
  }
}

import 'dart:io';
import 'package:args/command_runner.dart';
import 'package:fuex_cli/commands/generate_command.dart';
import 'package:fuex_cli/commands/watch_command.dart';
import 'package:fuex_cli/commands/page_command.dart';
import 'package:fuex_cli/commands/service_command.dart';
import 'package:fuex_cli/commands/widget_command.dart';
import 'package:fuex_cli/commands/schema_command.dart';
import 'package:fuex_cli/commands/repository_command.dart';
import 'package:fuex_cli/commands/ci_command.dart';
import 'package:fuex_cli/commands/view_command.dart';
import 'package:fuex_cli/commands/dev_command.dart';
import 'package:fuex_cli/commands/env_command.dart';
import 'package:fuex_cli/commands/init_command.dart';

Future<void> main(List<String> arguments) async {
  final runner = CommandRunner<void>(
    'fuex',
    'Fuex CLI - Flutter Meta-Framework tooling.',
  )
    ..addCommand(InitCommand())
    ..addCommand(GenerateCommand())
    ..addCommand(PageCommand())
    ..addCommand(ServiceCommand())
    ..addCommand(WidgetCommand())
    ..addCommand(SchemaCommand())
    ..addCommand(RepositoryCommand())
    ..addCommand(CiCommand())
    ..addCommand(ViewCommand())
    ..addCommand(DevCommand())
    ..addCommand(EnvCommand())
    ..addCommand(WatchCommand());

  try {
    await runner.run(arguments);
  } catch (e) {
    stdout.writeln('Error: $e');
    exit(1);
  }
}

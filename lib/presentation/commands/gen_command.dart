import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:bsda_cli/presentation/commands/gen_model_command.dart';

import '../resolvers/feature_resolver.dart';
import '../resolvers/migration_resolver.dart';
import '../resolvers/model_resolver.dart';
import '../resolvers/version_resolver.dart';
import 'gen_feature_command.dart';
import 'gen_migration_command.dart';
import 'gen_version_command.dart';
import 'wrapper/base_command.dart';

class GenCommand extends BaseCommand {
  final GenVersionCommand _genVersionCommand;
  final GenFeatureCommand _genFeatureCommand;
  final GenMigrationCommand _genMigrationCommand;
  final GenModelCommand _genModelCommand;

  @override
  final String name = 'gen';

  @override
  final String description = 'Generate version, feature, model or migration.';

  @override
  final ArgParser argParser = ArgParser.allowAnything();

  GenCommand({
    required GenVersionCommand genVersionCommand,
    required GenFeatureCommand genFeatureCommand,
    required GenMigrationCommand genMigrationCommand,
    required GenModelCommand genModelCommand,
  }) : _genVersionCommand = genVersionCommand,
       _genFeatureCommand = genFeatureCommand,
       _genMigrationCommand = genMigrationCommand,
       _genModelCommand = genModelCommand;

  @override
  Future<int> run() async {
    final args = argResults?.arguments ?? [];

    final hasVersion = hasOption(VersionResolverKeys.version, abbr: 'v');
    final hasFeature = hasOption(FeatureResolverKeys.feature, abbr: 'f');
    final hasMigration = hasOption(MigrationResolverKeys.migration, abbr: 'm');
    final hasModel = hasOption(ModelResolverKeys.model);

    final String targetSubcommand;
    if (hasVersion && !hasFeature && !hasMigration && !hasModel) {
      targetSubcommand = _genVersionCommand.name;
    } else if (hasFeature && hasVersion && !hasMigration && !hasModel) {
      targetSubcommand = _genFeatureCommand.name;
    } else if (hasModel && hasFeature && hasVersion && !hasMigration) {
      targetSubcommand = _genModelCommand.name;
    } else if (hasMigration && !hasVersion && !hasFeature && !hasModel) {
      targetSubcommand = _genMigrationCommand.name;
    } else {
      usageException(
        'Use one of these combinations:\n'
        '  ${_genVersionCommand.invocation}\n'
        '  ${_genFeatureCommand.invocation}\n'
        '  ${_genModelCommand.invocation}\n'
        '  ${_genMigrationCommand.invocation}\n',
      );
    }

    final internalRunner = CommandRunner<int>('bsda $name', description)
      ..addCommand(_genVersionCommand)
      ..addCommand(_genFeatureCommand)
      ..addCommand(_genMigrationCommand)
      ..addCommand(_genModelCommand);

    return await internalRunner.run([targetSubcommand, ...args]) ?? successCode;
  }
}

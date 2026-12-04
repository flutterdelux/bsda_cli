import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../resolvers/crud_resolver.dart';
import '../resolvers/feature_resolver.dart';
import '../resolvers/migration_resolver.dart';
import '../resolvers/model_resolver.dart';
import '../resolvers/version_resolver.dart';
import 'gen_crud_command.dart';
import 'gen_feature_command.dart';
import 'gen_migration_command.dart';
import 'gen_model_command.dart';
import 'gen_version_command.dart';
import 'wrapper/base_command.dart';

class GenCommand extends BaseCommand {
  final GenVersionCommand _genVersionCommand;
  final GenFeatureCommand _genFeatureCommand;
  final GenMigrationCommand _genMigrationCommand;
  final GenModelCommand _genModelCommand;
  final GenCrudCommand _genCrudCommand;

  @override
  final String name = 'gen';

  @override
  final String description =
      'Generate version, feature, model, crud template or migration.';

  @override
  final ArgParser argParser = ArgParser.allowAnything();

  GenCommand({
    required GenVersionCommand genVersionCommand,
    required GenFeatureCommand genFeatureCommand,
    required GenMigrationCommand genMigrationCommand,
    required GenModelCommand genModelCommand,
    required GenCrudCommand genCrudCommand,
  }) : _genVersionCommand = genVersionCommand,
       _genFeatureCommand = genFeatureCommand,
       _genMigrationCommand = genMigrationCommand,
       _genModelCommand = genModelCommand,
       _genCrudCommand = genCrudCommand;

  @override
  Future<int> run() async {
    final args = argResults?.arguments ?? [];

    final hasVersion = hasOption(VersionResolverKeys.version);
    final hasFeature = hasOption(FeatureResolverKeys.feature, abbr: 'f');
    final hasMigration = hasOption(MigrationResolverKeys.migration, abbr: 'm');
    final hasModel = hasOption(ModelResolverKeys.model);
    final hasCrud = hasFlag(CrudResolverKeys.crud);

    final isGenVersion =
        hasVersion && !hasFeature && !hasMigration && !hasModel && !hasCrud;
    final isGenFeature =
        hasFeature && hasVersion && !hasMigration && !hasModel && !hasCrud;
    final isGenModel =
        hasModel && hasFeature && hasVersion && !hasMigration && !hasCrud;
    final isGenCrud =
        hasCrud && hasModel && hasFeature && hasVersion && !hasMigration;
    final isGenMigration =
        hasMigration && !hasVersion && !hasFeature && !hasModel && !hasCrud;

    final BaseCommand? targetSubcommand = isGenVersion
        ? _genVersionCommand
        : isGenFeature
        ? _genFeatureCommand
        : isGenModel
        ? _genModelCommand
        : isGenCrud
        ? _genCrudCommand
        : isGenMigration
        ? _genMigrationCommand
        : null;

    if (targetSubcommand == null) {
      usageException(
        'Use one of these combinations:\n'
        '  ${_genVersionCommand.invocation}\n'
        '  ${_genFeatureCommand.invocation}\n'
        '  ${_genModelCommand.invocation}\n'
        '  ${_genCrudCommand.invocation}\n'
        '  ${_genMigrationCommand.invocation}',
      );
    }

    final internalRunner = CommandRunner<int>('bsda $name', description)
      ..addCommand(_genVersionCommand)
      ..addCommand(_genFeatureCommand)
      ..addCommand(_genMigrationCommand)
      ..addCommand(_genModelCommand)
      ..addCommand(_genCrudCommand);

    return await internalRunner.run([targetSubcommand.name, ...args]) ??
        successCode;
  }
}

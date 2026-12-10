import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../../resolvers/feature_resolver.dart';
import '../../resolvers/migration_resolver.dart';
import '../../resolvers/model_resolver.dart';
import '../../resolvers/sequence_resolver.dart';
import '../../resolvers/version_resolver.dart';
import '../wrapper/base_command.dart';
import 'rm_feature_command.dart';
import 'rm_migration_command.dart';
import 'rm_model_command.dart';
import 'rm_sequence_command.dart';
import 'rm_version_command.dart';

class RmCommand extends BaseCommand {
  final RmVersionCommand _rmVersionCommand;
  final RmFeatureCommand _rmFeatureCommand;
  final RmModelCommand _rmModelCommand;
  final RmSequenceCommand _rmSequenceCommand;
  final RmMigrationCommand _rmMigrationCommand;

  @override
  final String name = 'rm';

  @override
  final String description =
      'Remove version, feature, model, sequence template.';

  @override
  final ArgParser argParser = ArgParser.allowAnything();

  RmCommand({
    required RmVersionCommand rmVersionCommand,
    required RmFeatureCommand rmFeatureCommand,
    required RmModelCommand rmModelCommand,
    required RmSequenceCommand rmSequenceCommand,
    required RmMigrationCommand rmMigrationCommand,
  }) : _rmVersionCommand = rmVersionCommand,
       _rmFeatureCommand = rmFeatureCommand,
       _rmModelCommand = rmModelCommand,
       _rmSequenceCommand = rmSequenceCommand,
       _rmMigrationCommand = rmMigrationCommand;

  @override
  Future<int> run() async {
    final args = argResults?.arguments ?? [];

    final hasVersion = hasOption(VersionResolverKeys.version);
    final hasFeature = hasOption(FeatureResolverKeys.feature, abbr: 'f');
    final hasModel = hasOption(ModelResolverKeys.model);
    final hasSeq = hasOption(SequenceResolverKeys.seq);
    final hasMigration = hasOption(MigrationResolverKeys.migration, abbr: 'm');

    final isRmVersion =
        hasVersion && !hasFeature && !hasModel && !hasSeq && !hasMigration;
    final isRmFeature =
        hasFeature && hasVersion && !hasModel && !hasSeq && !hasMigration;
    final isRmModel =
        hasModel && hasFeature && hasVersion && !hasSeq && !hasMigration;
    final isRmSequence = hasSeq && hasFeature && hasVersion && !hasMigration;
    final isRmMigration =
        !hasVersion && !hasFeature && !hasModel && !hasSeq && hasMigration;

    final BaseCommand? targetSubcommand = isRmVersion
        ? _rmVersionCommand
        : isRmFeature
        ? _rmFeatureCommand
        : isRmModel
        ? _rmModelCommand
        : isRmSequence
        ? _rmSequenceCommand
        : isRmMigration
        ? _rmMigrationCommand
        : null;

    if (targetSubcommand == null) {
      usageException(
        'Use one of these combinations:\n'
        '  ${_rmVersionCommand.invocation}\n'
        '  ${_rmFeatureCommand.invocation}\n'
        '  ${_rmModelCommand.invocation}\n'
        '  ${_rmSequenceCommand.invocation}\n'
        '  ${_rmMigrationCommand.invocation}',
      );
    }

    final internalRunner = CommandRunner<int>('bsda $name', description)
      ..addCommand(_rmVersionCommand)
      ..addCommand(_rmFeatureCommand)
      ..addCommand(_rmModelCommand)
      ..addCommand(_rmSequenceCommand)
      ..addCommand(_rmMigrationCommand);

    return await internalRunner.run([targetSubcommand.name, ...args]) ??
        successCode;
  }
}

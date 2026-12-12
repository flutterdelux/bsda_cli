import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../../resolvers/feature_resolver.dart';
import '../../resolvers/migration_resolver.dart';
import '../../resolvers/model_resolver.dart';
import '../../resolvers/seed_resolver.dart';
import '../../resolvers/sequence_resolver.dart';
import '../../resolvers/version_resolver.dart';
import '../wrapper/base_command.dart';
import 'gen_feature_command.dart';
import 'gen_migration_command.dart';
import 'gen_model_command.dart';
import 'gen_seed_command.dart';
import 'gen_sequence_command.dart';
import 'gen_version_command.dart';

class GenCommand extends BaseCommand {
  final GenVersionCommand _genVersionCommand;
  final GenFeatureCommand _genFeatureCommand;
  final GenMigrationCommand _genMigrationCommand;
  final GenModelCommand _genModelCommand;
  final GenSequenceCommand _genSequenceCommand;
  final GenSeedCommand _genSeedCommand;

  @override
  final String name = 'gen';

  @override
  final String description =
      'Generate version, feature, model, sequence, migration, or seed.';

  @override
  final ArgParser argParser = ArgParser.allowAnything();

  GenCommand({
    required GenVersionCommand genVersionCommand,
    required GenFeatureCommand genFeatureCommand,
    required GenMigrationCommand genMigrationCommand,
    required GenModelCommand genModelCommand,
    required GenSequenceCommand genSequenceCommand,
    required GenSeedCommand genSeedCommand,
  }) : _genVersionCommand = genVersionCommand,
       _genFeatureCommand = genFeatureCommand,
       _genMigrationCommand = genMigrationCommand,
       _genModelCommand = genModelCommand,
       _genSequenceCommand = genSequenceCommand,
       _genSeedCommand = genSeedCommand;

  @override
  Future<int> run() async {
    final args = argResults?.arguments ?? [];

    final hasVersion = hasOption(VersionResolverKeys.version);
    final hasFeature = hasOption(FeatureResolverKeys.feature, abbr: 'f');
    final hasMigration = hasOption(MigrationResolverKeys.migration, abbr: 'm');
    final hasModel = hasOption(ModelResolverKeys.model);
    final hasSeq = hasOption(SequenceResolverKeys.seq);
    final hasSeed = hasOption(SeedResolverKeys.seed);

    final isGenVersion =
        hasVersion &&
        !hasFeature &&
        !hasMigration &&
        !hasModel &&
        !hasSeq &&
        !hasSeed;
    final isGenFeature =
        hasFeature &&
        hasVersion &&
        !hasMigration &&
        !hasModel &&
        !hasSeq &&
        !hasSeed;
    final isGenModel =
        hasModel &&
        hasFeature &&
        hasVersion &&
        !hasMigration &&
        !hasSeq &&
        !hasSeed;
    final isGenSequence =
        hasSeq && hasFeature && hasVersion && !hasMigration && !hasSeed;
    final isGenMigration =
        hasMigration &&
        !hasVersion &&
        !hasFeature &&
        !hasModel &&
        !hasSeq &&
        !hasSeed;
    final isGenSeed =
        hasSeed &&
        !hasVersion &&
        !hasFeature &&
        !hasMigration &&
        !hasModel &&
        !hasSeq;

    final BaseCommand? targetSubcommand = isGenVersion
        ? _genVersionCommand
        : isGenFeature
        ? _genFeatureCommand
        : isGenModel
        ? _genModelCommand
        : isGenSequence
        ? _genSequenceCommand
        : isGenMigration
        ? _genMigrationCommand
        : isGenSeed
        ? _genSeedCommand
        : null;

    if (targetSubcommand == null) {
      usageException(
        'Use one of these combinations:\n'
        '  ${_genVersionCommand.invocation}\n'
        '  ${_genFeatureCommand.invocation}\n'
        '  ${_genModelCommand.invocation}\n'
        '  ${_genSequenceCommand.invocation}\n'
        '  ${_genMigrationCommand.invocation}\n'
        '  ${_genSeedCommand.invocation}',
      );
    }

    final internalRunner = CommandRunner<int>('bsda $name', description)
      ..addCommand(_genVersionCommand)
      ..addCommand(_genFeatureCommand)
      ..addCommand(_genMigrationCommand)
      ..addCommand(_genSeedCommand)
      ..addCommand(_genModelCommand)
      ..addCommand(_genSequenceCommand);

    return await internalRunner.run([targetSubcommand.name, ...args]) ??
        successCode;
  }
}

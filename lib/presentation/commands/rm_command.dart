import 'package:args/args.dart';
import 'package:args/command_runner.dart';

import '../resolvers/feature_resolver.dart';
import '../resolvers/model_resolver.dart';
import '../resolvers/sequence_resolver.dart';
import '../resolvers/version_resolver.dart';
import 'rm_feature_command.dart';
import 'rm_model_command.dart';
import 'rm_sequence_command.dart';
import 'rm_version_command.dart';
import 'wrapper/base_command.dart';

class RmCommand extends BaseCommand {
  final RmVersionCommand _rmVersionCommand;
  final RmFeatureCommand _rmFeatureCommand;
  final RmModelCommand _rmModelCommand;
  final RmSequenceCommand _rmSequenceCommand;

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
  }) : _rmVersionCommand = rmVersionCommand,
       _rmFeatureCommand = rmFeatureCommand,
       _rmModelCommand = rmModelCommand,
       _rmSequenceCommand = rmSequenceCommand;

  @override
  Future<int> run() async {
    final args = argResults?.arguments ?? [];

    final hasVersion = hasOption(VersionResolverKeys.version);
    final hasFeature = hasOption(FeatureResolverKeys.feature, abbr: 'f');
    final hasModel = hasOption(ModelResolverKeys.model);
    final hasSeq = hasOption(SequenceResolverKeys.seq);

    final isRmVersion = hasVersion && !hasFeature && !hasModel && !hasSeq;
    final isRmFeature = hasFeature && hasVersion && !hasModel && !hasSeq;
    final isRmModel = hasModel && hasFeature && hasVersion && !hasSeq;
    final isRmSequence = hasSeq && hasFeature && hasVersion;

    final BaseCommand? targetSubcommand = isRmVersion
        ? _rmVersionCommand
        : isRmFeature
        ? _rmFeatureCommand
        : isRmModel
        ? _rmModelCommand
        : isRmSequence
        ? _rmSequenceCommand
        : null;

    if (targetSubcommand == null) {
      usageException(
        'Use one of these combinations:\n'
        '  ${_rmVersionCommand.invocation}\n'
        '  ${_rmFeatureCommand.invocation}\n'
        '  ${_rmModelCommand.invocation}\n'
        '  ${_rmSequenceCommand.invocation}',
      );
    }

    final internalRunner = CommandRunner<int>('bsda $name', description)
      ..addCommand(_rmVersionCommand)
      ..addCommand(_rmFeatureCommand)
      ..addCommand(_rmModelCommand)
      ..addCommand(_rmSequenceCommand);

    return await internalRunner.run([targetSubcommand.name, ...args]) ??
        successCode;
  }
}

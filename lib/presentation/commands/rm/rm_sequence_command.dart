import '../../../core/extensions/arg_results_x.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/sequence_param.dart';
import '../../../infrastructure/services/sequence_service.dart';
import '../../resolvers/sequence_resolver.dart';
import '../wrapper/feature_gate_command.dart';

class RmSequenceCommand extends FeatureGateCommand {
  final SequenceService _sequenceService;

  RmSequenceCommand({
    required SequenceService sequenceService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _sequenceService = sequenceService {
    argParser.addOption(
      SequenceResolverKeys.seq,
      help: 'Sequence method name in snake_case (e.g., --seq create_note).',
    );
  }

  @override
  String get name => 'sequence';

  @override
  String get description =>
      'Removes a sequence method and route from Handler, Service, and Repository.';

  @override
  String get invocation =>
      'bsda rm --seq <method_name> -f <feature> --ver <version>';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final SequenceParam seq;
    try {
      seq = SequenceResolver.resolve(
        data: {...argResults?.toMap() ?? {}},
        feature: feature,
        isRemoval: true,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    final progress = logger.progress(
      'Removing sequence "${seq.sequenceName}" from feature "${feature.featureName}"...',
    );

    try {
      await _sequenceService.remove(
        sequence: seq,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete('Sequence "${seq.sequenceName}" removed successfully!');

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Sequence Removal Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to remove sequence: $e');
      return errorSystem;
    }
  }
}

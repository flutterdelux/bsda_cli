import '../../../core/extensions/arg_results_x.dart';
import '../../../core/extensions/sequence_param_x.dart';
import '../../../domain/params/feature_param.dart';
import '../../../domain/params/sequence_param.dart';
import '../../../infrastructure/services/helpers/file_service.dart';
import '../../../infrastructure/services/sequence_service.dart';
import '../../resolvers/sequence_resolver.dart';
import '../wrapper/feature_gate_command.dart';

class GenSequenceCommand extends FeatureGateCommand {
  final SequenceService _sequenceService;
  final FileService _fileService;

  GenSequenceCommand({
    required SequenceService sequenceService,
    required FileService fileService,
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
  }) : _sequenceService = sequenceService,
       _fileService = fileService {
    argParser
      ..addOption(
        SequenceResolverKeys.seq,
        help: 'Sequence method name in snake_case (e.g., --seq create_note).',
      )
      ..addOption(
        SequenceResolverKeys.action,
        help: 'HTTP action: get, post, put, patch, or delete.',
      )
      ..addOption(
        SequenceResolverKeys.path,
        help: 'Route path (defaults to /<feature>, e.g., --path "/note/<id>").',
      )
      ..addFlag(
        SequenceResolverKeys.isList,
        negatable: false,
        help: 'Indicates if return type is a List of models.',
      )
      ..addOption(
        SequenceResolverKeys.model,
        help: 'Optional domain/return model name for Repo & Service.',
      )
      ..addOption(
        SequenceResolverKeys.req,
        help:
            'Optional request model name for Handler validation & Service/Repo param.',
      )
      ..addFlag(
        SequenceResolverKeys.withHurl,
        negatable: false,
        defaultsTo: false,
        help:
            'Generate or append a Hurl request block in test/hurl/<ver>/<feature>.hurl.',
      );
  }

  @override
  String get name => 'sequence';

  @override
  String get description =>
      'Generates and wires a complete Handler -> Service -> Repository method sequence.';
  @override
  String get invocation =>
      'bsda gen --seq <name> --act <get|post|put|patch|delete> --path <route> -f <feature> --ver <version> [--list] [--model <model>] [--req <req_model>] [--hurl]';

  @override
  bool get featureShouldExists => true;

  @override
  Future<int> handleFeatureGate(FeatureParam feature) async {
    final SequenceParam seq;
    try {
      seq = SequenceResolver.resolve(
        data: argResults?.toMap() ?? {},
        feature: feature,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    if (seq.hasModel && !await _fileService.exists(seq.modelPath!)) {
      logger.error(
        'Model "${seq.modelName}.dart" not found at ${seq.modelPath}.',
      );
      return errorUsage;
    }

    if (seq.hasReq && !await _fileService.exists(seq.reqModelPath!)) {
      logger.error(
        'Request model "${seq.reqModelName}.dart" not found at ${seq.reqModelPath}.',
      );
      return errorUsage;
    }

    final progress = logger.progress(
      'Generating sequence "${seq.sequenceName}" for feature "${feature.featureName}"...',
    );

    try {
      await _sequenceService.generate(
        sequence: seq,
        onProgress: (msg) => progress.update(msg),
      );
      progress.complete(
        'Sequence "${seq.sequenceName}" generated successfully!',
      );

      final reportBuffer = reportService.generateReport(
        operationLabel: 'Sequence Generation Summary',
      );
      logger.log(reportBuffer.toString());
      return successCode;
    } catch (e) {
      progress.fail('Failed to generate sequence: $e');
      return errorSystem;
    }
  }
}

import '../../core/extensions/arg_results_x.dart';
import '../../domain/params/backend_param.dart';
import '../../domain/params/hurl_param.dart';
import '../../infrastructure/services/hurl_service.dart';
import '../resolvers/hurl_resolver.dart';
import 'wrapper/workspace_guard_command.dart';

class HurlCommand extends WorkspaceGuardCommand {
  final HurlService _hurlService;

  HurlCommand({
    required super.configService,
    required super.logger,
    required super.reportService,
    required super.directoryService,
    required HurlService hurlService,
  }) : _hurlService = hurlService {
    argParser
      ..addOption(
        HurlResolverKeys.version,
        help: 'Target API version directory inside test/hurl (e.g., --ver v1).',
      )
      ..addOption(
        HurlResolverKeys.feature,
        abbr: 'f',
        help:
            'Target feature .hurl file inside the version directory (e.g., -f note).',
      )
      ..addFlag(
        HurlResolverKeys.isDetail,
        negatable: false,
        defaultsTo: false,
        help: 'Print detailed HTTP request and response output.',
      );
  }

  @override
  String get name => 'hurl';

  @override
  String get description =>
      'Run Hurl API tests using the PORT configured in project .env.';

  @override
  String get invocation =>
      'bsda hurl [--ver <version>] [-f <feature>] [--detail]';

  @override
  Future<int> handle(BackendParam backend) async {
    final HurlParam hurl;
    try {
      hurl = HurlResolver.resolve(
        data: argResults?.toMap() ?? {},
        backend: backend,
      );
    } catch (e) {
      logger.error(e is FormatException ? e.message : e.toString());
      logger.log('Usage: $invocation');
      return errorUsage;
    }

    try {
      await _hurlService.run(hurl: hurl, onProgress: (msg) => logger.info(msg));
      return successCode;
    } catch (e) {
      logger.error('Hurl execution failed: $e');
      return errorSystem;
    }
  }
}

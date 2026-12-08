import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';

Middleware requestLoggerMiddleware() {
  final log = Logger('HTTP');

  return (innerHandler) {
    return (request) async {
      final watch = Stopwatch()..start();
      final response = await innerHandler(request);
      watch.stop();

      final elapsed = '${watch.elapsedMilliseconds}ms';
      final path = request.requestedUri.path;
      final message =
          '${request.method} $path [${response.statusCode}] ($elapsed)';

      if (response.statusCode >= 500) {
        log.severe(message);
      } else if (response.statusCode >= 400) {
        log.warning(message);
      } else {
        log.info(message);
      }

      return response;
    };
  };
}

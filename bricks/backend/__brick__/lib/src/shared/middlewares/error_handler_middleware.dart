import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';

import '../errors/app_exception.dart';
import '../models/response_body.dart';
import '../utils/response_helper.dart';

Middleware errorHandlerMiddleware() => (innerHandler) {
  final log = Logger('ErrorHandlerMiddleware');

  return (request) async {
    try {
      return await innerHandler(request);
    } on AppException catch (error) {
      return switch (error) {
        NotFoundException(:final resource) => ResponseHelper.notFound(
          resource: resource,
        ),
        ConflictException(:final message, :final errors) =>
          ResponseHelper.conflict(message: message, errors: errors),
      };
    } catch (error, stackTrace) {
      log.severe('Unhandled server exception.', error, stackTrace);

      return ResponseHelper.build(
        500,
        body: ResponseBody.error(
          message: 'An unexpected internal server error occurred.',
          code: 'INTERNAL_SERVER_ERROR',
          errors: [error.toString()],
        ),
      );
    }
  };
};

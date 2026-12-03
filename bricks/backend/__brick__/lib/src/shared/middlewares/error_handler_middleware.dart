import 'package:shelf/shelf.dart';

import '../models/response_body.dart';
import '../utils/response_helper.dart';

Middleware errorHandlerMiddleware() => (innerHandler) {
  return (request) async {
    try {
      return await innerHandler(request);
    } catch (error, stackTrace) {
      print('CRASH: $error\n$stackTrace');

      return ResponseHelper.build(
        500,
        body: const ResponseBody.error(
          message: 'An unexpected internal server error occurred.',
          code: 'INTERNAL_SERVER_ERROR',
        ),
      );
    }
  };
};

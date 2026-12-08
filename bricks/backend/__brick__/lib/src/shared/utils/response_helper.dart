import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../models/pagination_meta.dart';
import '../models/response_body.dart';

abstract final class ResponseHelper {
  static Map<String, String> get jsonHeaders => {
    'Content-Type': 'application/json; charset=utf-8',
  };

  static Response build(
    int statusCode, {
    required ResponseBody body,
    Map<String, String>? headers,
  }) {
    return Response(
      statusCode,
      body: jsonEncode(body.toOrderedJson()),
      headers: headers ?? jsonHeaders,
    );
  }

  /// `201`
  /// `resource` created successfully.
  static Response created({required String resource, dynamic data}) {
    return ResponseHelper.build(
      201,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} created successfully.',
        data: data,
      ),
    );
  }

  /// `200`
  /// `resource` updated successfully.
  static Response updated({required String resource, dynamic data}) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} updated successfully.',
        data: data,
      ),
    );
  }

  /// `204`
  static Response deleted({required String resource}) {
    return Response(204);
  }

  /// `200`
  /// `resource` found successfully.
  static Response found({required String resource, dynamic data}) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} found successfully.',
        data: data,
      ),
    );
  }

  /// `404`
  /// `resource` not found.
  static Response notFound({required String resource, List<String>? errors}) {
    return ResponseHelper.build(
      404,
      body: ResponseBody.error(
        message: '${_capitalize(resource)} not found.',
        code: 'RESOURCE_NOT_FOUND',
        errors: errors,
      ),
    );
  }

  /// `200`
  /// `resource` fetched successfully.
  static Response fetched({required String resource, dynamic data}) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} fetched successfully.',
        data: data,
      ),
    );
  }

  /// `200`
  /// `resource` fetched successfully.
  static Response pagination({
    required String resource,
    required PaginationMeta meta,
    dynamic data,
  }) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} fetched successfully',
        meta: meta.toJson(),
        data: data,
      ),
    );
  }

  /// `405`
  /// Method Not Allowed.
  static Response methodNotAllowedExcept(List<String> supportedMethods) {
    return ResponseHelper.build(
      405,
      body: const ResponseBody.error(
        message: 'Method Not Allowed',
        code: 'METHOD_NOT_ALLOWED',
      ),
      headers: {'Allow': supportedMethods.join(', '), ...jsonHeaders},
    );
  }

  /// `401`
  /// Valid authentication credentials are required to access this resource.
  static Response unauthenticated() {
    return ResponseHelper.build(
      401,
      body: const ResponseBody.error(
        message:
            'Valid authentication credentials are required to access this resource.',
        code: 'UNAUTHENTICATED',
      ),
    );
  }

  /// `403`
  /// You do not have permission to access this resource.
  static Response forbidden() {
    return ResponseHelper.build(
      403,
      body: const ResponseBody.error(
        message: 'You do not have permission to access this resource.',
        code: 'FORBIDDEN',
      ),
    );
  }

  /// `400`
  /// Invalid payload.
  static Response malformedJson([List<String> errors = const []]) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid payload.',
        code: 'MALFORMED_JSON',
        errors: errors,
      ),
    );
  }

  /// `400`
  /// Invalid request input.
  static Response badRequest([List<String> errors = const []]) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid request input.',
        code: 'INVALID_Input',
        errors: errors,
      ),
    );
  }

  /// `400`
  /// Invalid query parameters.
  static Response invalidQueryParameters([List<String> errors = const []]) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid query parameters.',
        code: 'INVALID_QUERY_PARAMETER',
        errors: errors,
      ),
    );
  }

  /// `400`
  /// Validation failed.
  static Response validationError([List<String> errors = const []]) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Validation failed.',
        code: 'VALIDATION_ERROR',
        errors: errors,
      ),
    );
  }

  /// `409`
  /// Resource conflict.
  static Response conflict({
    String message = 'Resource conflict.',
    List<String> errors = const [],
  }) {
    return ResponseHelper.build(
      409,
      body: ResponseBody.error(
        message: message,
        code: 'CONFLICT',
        errors: errors,
      ),
    );
  }
}

String _capitalize(String s) => s.isNotEmpty
    ? s.replaceFirstMapped(
        RegExp(r'.'),
        (match) => match.group(0)?.toUpperCase() ?? '',
      )
    : s;

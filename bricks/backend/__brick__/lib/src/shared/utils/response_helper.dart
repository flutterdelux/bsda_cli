import 'dart:convert';

import 'package:shelf/shelf.dart';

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

  static Response created(String resource, Map<String, dynamic> data) {
    return ResponseHelper.build(
      201,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} created successfully',
        data: data,
      ),
    );
  }

  static Response updated(String resource, Map<String, dynamic> data) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} updated successfully.',
        data: data,
      ),
    );
  }

  static Response deleted(String resource, String id) {
    return Response(204);
  }

  static Response found(String resource, Map<String, dynamic> data) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} found successfully',
        data: data,
      ),
    );
  }

  static Response notFound(String resource, List<String>? errors) {
    return ResponseHelper.build(
      404,
      body: ResponseBody.error(
        message: '${_capitalize(resource)} not found',
        code: 'RESOURCE_NOT_FOUND',
        errors: errors,
      ),
    );
  }

  static Response fetched(String resource, Map<String, dynamic> data) {
    return ResponseHelper.build(
      200,
      body: ResponseBody.success(
        message: '${_capitalize(resource)} fetched successfully',
        data: data,
      ),
    );
  }

  static Response methodNotAllowedExcept(String supportedMethods) {
    return ResponseHelper.build(
      405,
      body: const ResponseBody.error(
        message: 'Method Not Allowed',
        code: 'METHOD_NOT_ALLOWED',
      ),
      headers: {'Allow': supportedMethods, ...jsonHeaders},
    );
  }

  static Response unauthenticated(String message) {
    return ResponseHelper.build(
      401,
      body: ResponseBody.error(message: message, code: 'UNAUTHENTICATED'),
    );
  }

  static Response forbidden(String message) {
    return ResponseHelper.build(
      403,
      body: ResponseBody.error(message: message, code: 'FORBIDDEN'),
    );
  }

  static Response malformedJson(List<String> errors) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid payload',
        code: 'MALFORMED_JSON',
        errors: errors,
      ),
    );
  }

  static Response badRequest(List<String> errors) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid input request',
        code: 'INVALID_Input',
        errors: errors,
      ),
    );
  }

  static Response invalidQueryParameters(List<String> errors) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Invalid query parameters',
        code: 'INVALID_QUERY_PARAMETER',
        errors: errors,
      ),
    );
  }

  static Response validationError(List<String> errors) {
    return ResponseHelper.build(
      400,
      body: ResponseBody.error(
        message: 'Validation failed',
        code: 'VALIDATION_ERROR',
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

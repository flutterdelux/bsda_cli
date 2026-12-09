import 'dart:convert';

abstract final class RequestValidator {
  static List<String> checkAllowedKeys({
    required Map<String, dynamic> payload,
    required Set<String> allowedKeys,
  }) {
    final errors = <String>[];

    for (final key in payload.keys) {
      if (!allowedKeys.contains(key)) {
        errors.add('Key $key is not allowed.');
      }
    }

    return errors;
  }

  static ({Map<String, dynamic>? payload, String? error}) parseBody(
    String rawPayload,
  ) {
    try {
      final decoded = jsonDecode(rawPayload);

      if (decoded is! Map<String, dynamic>) {
        return (payload: null, error: 'Payload must be a valid JSON object');
      }

      return (payload: decoded, error: null);
    } catch (_) {
      return (payload: null, error: 'Malformed JSON payload or empty body');
    }
  }
}

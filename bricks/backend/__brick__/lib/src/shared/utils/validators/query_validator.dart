typedef QueryParameterRule = ({
  Object? Function(String rawValue) parser,
  String expectedValueDescription,
});

abstract final class QueryValidator {
  static ({Map<String, Object?> values, List<String> errors})
  parseQueryParameters({
    required Map<String, String> queryParams,
    required Map<String, QueryParameterRule> rules,
  }) {
    final parsedValues = <String, Object?>{};
    final errors = <String>[];

    for (final entry in rules.entries) {
      final parameterName = entry.key;
      final rule = entry.value;
      final rawValue = queryParams[parameterName];

      if (rawValue == null) {
        continue;
      }

      final parsedValue = rule.parser(rawValue);
      if (parsedValue == null) {
        errors.add(
          'Query parameter $parameterName must be ${rule.expectedValueDescription}.',
        );
        continue;
      }

      parsedValues[parameterName] = parsedValue;
    }

    return (values: parsedValues, errors: errors);
  }
}

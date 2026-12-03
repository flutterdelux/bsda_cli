abstract final class DefaultValue {
  static String fromType(String type) {
    return switch (type) {
      'String' => "''",
      'int' => '0',
      'double' => '0.0',
      'bool' => 'false',
      'num' => '0',
      'Map' => '{}',
      _ => '',
    };
  }
}

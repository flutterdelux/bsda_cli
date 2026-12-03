abstract final class Rules {
  static final _snakeCaseRegExp = RegExp(r'^[a-z]+(_[a-z0-9]+)*$');
  static final _pascalCaseRegExp = RegExp(r'^[A-Z][a-zA-Z0-9]*$');
  static final _versionRegExp = RegExp(r'^v[1-9][0-9]*$');

  static final backendRegExp = _snakeCaseRegExp;
  static const backendDescription =
      'Backend name must strictly use snake_case format '
      '(lowercase letters separated by underscores, e.g., delux_erp).';

  static final versionRegExp = _versionRegExp;
  static const versionDescription =
      'Version name must start with "v" followed by a positive integer '
      '(e.g., v1, v2).';

  static final featureRegExp = _snakeCaseRegExp;
  static const featureDescription =
      'Feature name must be in strict snake_case (e.g., notes, user_profile, payment).';

  static final migrationRegExp = _snakeCaseRegExp;
  static const migrationDescription =
      'Migration name must be in strict snake_case '
      '(e.g., create_notes_table, add_is_pinned_to_notes).';

  static final enumRegExp = _snakeCaseRegExp;
  static const enumDescription =
      'Enum name must be in strict snake_case (e.g., payment_method, role).';

  static final enumValueRegExp = _snakeCaseRegExp;
  static const enumValueDescription =
      'Enum value must be in strict snake_case (e.g., todo, in_progress).';

  static final modelRegExp = _snakeCaseRegExp;
  static const modelDescription =
      'Model name must be in strict snake_case (e.g., note, note_dto, user_response).';

  static final propNameRegExp = _snakeCaseRegExp;
  static const propNameDescription =
      'Property name must be in strict snake_case (e.g., name, title, created_at).';

  static final propConverterRegExp = _pascalCaseRegExp;
  static const propConverterDescription =
      'Converter class must be in strict PascalCase (e.g., TaskStatusConverter, UtcDateTimeConverter).';
}

import '../../domain/models/prop_model.dart';

extension PropModelX on PropModel {
  bool get isDateTime => type == 'DateTime';
  bool get isNullableDateTime => type == 'DateTime?';

  bool get isDouble => type == 'double';
  bool get isNullableDouble => type == 'double?';

  bool get isUserRole => type == 'UserRole';
  bool get isNullableUserRole => type == 'UserRole?';

  bool get hasDateTime => isDateTime || isNullableDateTime;
  bool get hasDouble => isDouble || isNullableDouble;
  bool get hasUserRole => isUserRole || isNullableUserRole;
}

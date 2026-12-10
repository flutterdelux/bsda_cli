import 'package:bsda_cli/domain/params/backend_param.dart';
import 'package:test/test.dart';

void main() {
  group('BackendParam', () {
    test(''
        'Given only required backendName and backendPath, '
        'When BackendParam is instantiated, '
        'Then defaults roles to ["user"], withDrb to false, and withExample to false'
        '', () {
      const param = BackendParam(
        backendName: 'delux_pos',
        backendPath: '/tmp/delux_pos',
      );

      expect(param.backendName, equals('delux_pos'));
      expect(param.backendPath, equals('/tmp/delux_pos'));
      expect(param.roles, equals(['user']));
      expect(param.withDrb, isFalse);
      expect(param.withExample, isFalse);
    });
  });
}

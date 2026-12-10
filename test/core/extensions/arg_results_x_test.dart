import 'package:args/args.dart';
import 'package:bsda_cli/core/extensions/arg_results_x.dart';
import 'package:test/test.dart';

void main() {
  group('ArgResultsX', () {
    test(''
        'Given parsed CLI options, flags with defaults, and unparsed null options, '
        'When toMap is called, '
        'Then includes parsed and non-null options while omitting null unparsed options'
        '', () {
      final parser = ArgParser()
        ..addOption('ver')
        ..addOption('feature', abbr: 'f')
        ..addOption('table')
        ..addFlag('list', defaultsTo: false);

      final results = parser.parse(['--ver', 'v1', '-f', 'note']);

      final map = results.toMap();

      expect(map, equals({'ver': 'v1', 'feature': 'note', 'list': false}));
      expect(map.containsKey('table'), isFalse);
    });
  });
}

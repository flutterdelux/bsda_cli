import 'package:bsda_cli/core/constants/rules.dart';
import 'package:test/test.dart';

void main() {
  group('Rules', () {
    group('backendRegExp', () {
      test(''
          'Given valid backend names in snake_case, '
          'When backendRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.backendRegExp.hasMatch('delux_erp'), isTrue);
        expect(Rules.backendRegExp.hasMatch('pos'), isTrue);
      });

      test(''
          'Given invalid backend names, '
          'When backendRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.backendRegExp.hasMatch('DeluxErp'), isFalse);
        expect(Rules.backendRegExp.hasMatch('delux-erp'), isFalse);
        expect(Rules.backendRegExp.hasMatch('1delux'), isFalse);
      });
    });

    group('versionRegExp', () {
      test(''
          'Given valid version strings starting with v and positive integer, '
          'When versionRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.versionRegExp.hasMatch('v1'), isTrue);
        expect(Rules.versionRegExp.hasMatch('v2'), isTrue);
        expect(Rules.versionRegExp.hasMatch('v10'), isTrue);
      });

      test(''
          'Given invalid version strings, '
          'When versionRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.versionRegExp.hasMatch('v0'), isFalse);
        expect(Rules.versionRegExp.hasMatch('V1'), isFalse);
        expect(Rules.versionRegExp.hasMatch('1'), isFalse);
        expect(Rules.versionRegExp.hasMatch('v1.0'), isFalse);
      });
    });

    group('featureRegExp', () {
      test(''
          'Given valid feature names in snake_case, '
          'When featureRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.featureRegExp.hasMatch('notes'), isTrue);
        expect(Rules.featureRegExp.hasMatch('user_profile'), isTrue);
      });

      test(''
          'Given invalid feature names, '
          'When featureRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.featureRegExp.hasMatch('UserProfile'), isFalse);
        expect(Rules.featureRegExp.hasMatch('user__profile'), isFalse);
      });
    });

    group('migrationRegExp', () {
      test(''
          'Given valid migration names in snake_case, '
          'When migrationRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.migrationRegExp.hasMatch('create_notes_table'), isTrue);
        expect(
          Rules.migrationRegExp.hasMatch('add_is_pinned_to_notes'),
          isTrue,
        );
      });

      test(''
          'Given invalid migration names, '
          'When migrationRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.migrationRegExp.hasMatch('CreateNotesTable'), isFalse);
        expect(Rules.migrationRegExp.hasMatch('create_notes_'), isFalse);
      });
    });

    group('modelRegExp', () {
      test(''
          'Given valid model names in snake_case, '
          'When modelRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.modelRegExp.hasMatch('note'), isTrue);
        expect(Rules.modelRegExp.hasMatch('user_response'), isTrue);
      });

      test(''
          'Given invalid model names, '
          'When modelRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.modelRegExp.hasMatch('UserResponse'), isFalse);
        expect(Rules.modelRegExp.hasMatch('_note'), isFalse);
      });
    });

    group('propNameRegExp', () {
      test(''
          'Given valid property names in snake_case, '
          'When propNameRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.propNameRegExp.hasMatch('title'), isTrue);
        expect(Rules.propNameRegExp.hasMatch('created_at'), isTrue);
      });

      test(''
          'Given invalid property names, '
          'When propNameRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.propNameRegExp.hasMatch('createdAt'), isFalse);
        expect(Rules.propNameRegExp.hasMatch('1field'), isFalse);
      });
    });

    group('tableRegExp', () {
      test(''
          'Given valid table names in snake_case, '
          'When tableRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.tableRegExp.hasMatch('notes'), isTrue);
        expect(Rules.tableRegExp.hasMatch('note_categories'), isTrue);
      });

      test(''
          'Given invalid table names, '
          'When tableRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.tableRegExp.hasMatch('NoteCategories'), isFalse);
        expect(Rules.tableRegExp.hasMatch('note-categories'), isFalse);
      });
    });

    group('sequenceRegExp', () {
      test(''
          'Given valid sequence names in snake_case, '
          'When sequenceRegExp is tested, '
          'Then returns true'
          '', () {
        expect(Rules.sequenceRegExp.hasMatch('create_note'), isTrue);
        expect(Rules.sequenceRegExp.hasMatch('get_note_list'), isTrue);
      });

      test(''
          'Given invalid sequence names, '
          'When sequenceRegExp is tested, '
          'Then returns false'
          '', () {
        expect(Rules.sequenceRegExp.hasMatch('createNote'), isFalse);
        expect(Rules.sequenceRegExp.hasMatch('create note'), isFalse);
      });
    });
  });
}

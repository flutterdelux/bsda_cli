import 'package:bsda_cli/infrastructure/text_modifiers/string_extension.dart';
import 'package:test/test.dart';

void main() {
  group('StringCasingExtension', () {
    group('from snake_case', () {
      test(''
          'Given a multi-word snake_case string, '
          'When pascalCase is accessed, '
          'Then converts to PascalCase'
          '', () {
        expect('note_category'.pascalCase, equals('NoteCategory'));
        expect('note'.pascalCase, equals('Note'));
      });

      test(''
          'Given a multi-word snake_case string, '
          'When camelCase is accessed, '
          'Then converts to camelCase'
          '', () {
        expect('note_category'.camelCase, equals('noteCategory'));
        expect('get_note_list'.camelCase, equals('getNoteList'));
        expect('note'.camelCase, equals('note'));
      });

      test(''
          'Given a multi-word snake_case string, '
          'When capitalCase is accessed, '
          'Then capitalizes only the first word separated by spaces'
          '', () {
        expect('note_category'.capitalCase, equals('Note category'));
        expect('create_notes_table'.capitalCase, equals('Create notes table'));
      });

      test(''
          'Given a multi-word snake_case string, '
          'When titleCase is accessed, '
          'Then capitalizes every word separated by spaces'
          '', () {
        expect('note_category'.titleCase, equals('Note Category'));
        expect('get_note_list'.titleCase, equals('Get Note List'));
      });

      test(''
          'Given a multi-word snake_case string, '
          'When kebabCase is accessed, '
          'Then replaces underscores with hyphens'
          '', () {
        expect('note_category'.kebabCase, equals('note-category'));
        expect('note'.kebabCase, equals('note'));
      });

      test(''
          'Given a multi-word snake_case string, '
          'When sentenceCase is accessed, '
          'Then converts to lowercase space-separated words'
          '', () {
        expect('NOTE_CATEGORY'.sentenceCase, equals('note category'));
        expect('create_notes_table'.sentenceCase, equals('create notes table'));
      });

      test(''
          'Given an empty string or consecutive underscores, '
          'When casing getters are accessed, '
          'Then handles empty segments safely without throwing'
          '', () {
        expect(''.pascalCase, equals(''));
        expect(''.camelCase, equals(''));
        expect('note__category'.pascalCase, equals('NoteCategory'));
      });
    });

    group('from PascalCase', () {
      test(''
          'Given a PascalCase string, '
          'When snakeCase is accessed, '
          'Then converts to snake_case'
          '', () {
        expect('NoteCategory'.snakeCase, equals('note_category'));
        expect('GetNoteList'.snakeCase, equals('get_note_list'));
        expect('Note'.snakeCase, equals('note'));
      });
    });
  });
}

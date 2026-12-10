import 'package:bsda_cli/domain/enums/http_action.dart';
import 'package:bsda_cli/domain/models/prop_model.dart';
import 'package:bsda_cli/domain/params/sequence_param.dart';

import 'package:bsda_cli/infrastructure/templates/repository/repo_sql_helper.dart';
import 'package:test/test.dart';

void main() {
  const baseSeq = SequenceParam(
    backendName: 'delux_pos',
    backendPath: '/tmp/delux_pos',
    versionName: 'v1',
    featureName: 'note',
    sequenceName: 'get_note_list',
    action: HttpAction.get,
    routePath: '/notes',
    isList: true,
    modelName: 'note',
    reqModelName: 'note_request',
  );

  group('RepoSqlHelper', () {
    group('tableExpr, colExpr, and paramKeyExpr', () {
      test(''
          'Given hasTableName is true, '
          'When tableExpr, colExpr, and paramKeyExpr are called, '
          'Then generates static model tableName and col constants'
          '', () {
        expect(
          RepoSqlHelper.tableExpr(baseSeq, hasTableName: true),
          equals(r'${Note.tableName}'),
        );
        expect(
          RepoSqlHelper.colExpr(baseSeq, 'created_at', hasTableName: true),
          equals(r'${Note.colCreatedAt}'),
        );
        expect(
          RepoSqlHelper.paramKeyExpr(baseSeq, 'created_at', hasTableName: true),
          equals('Note.colCreatedAt'),
        );
      });

      test(''
          'Given hasTableName is false, '
          'When tableExpr, colExpr, and paramKeyExpr are called, '
          'Then falls back to raw snake_case feature and column names'
          '', () {
        expect(
          RepoSqlHelper.tableExpr(baseSeq, hasTableName: false),
          equals('note'),
        );
        expect(
          RepoSqlHelper.colExpr(baseSeq, 'created_at', hasTableName: false),
          equals('created_at'),
        );
        expect(
          RepoSqlHelper.paramKeyExpr(
            baseSeq,
            'created_at',
            hasTableName: false,
          ),
          equals("'created_at'"),
        );
      });
    });

    group('buildSelectParts', () {
      test(''
          'Given empty modelProps, '
          'When buildSelectParts is called, '
          'Then defaults cols to wildcard *'
          '', () {
        final parts = RepoSqlHelper.buildSelectParts(
          baseSeq,
          const [],
          hasTableName: true,
        );

        expect(parts.table, equals(r'${Note.tableName}'));
        expect(parts.cols, equals('*'));
        expect(parts.where, isEmpty);
        expect(parts.params, isEmpty);
      });

      test(''
          'Given modelProps and reqProps with hasTableName true, '
          'When buildSelectParts is called, '
          'Then formats SELECT columns, WHERE clause, and parameter entries'
          '', () {
        const modelProps = [
          PropModel(type: 'int', name: 'id', defaultValue: ''),
          PropModel(type: 'String', name: 'title', defaultValue: ''),
        ];
        const reqProps = [PropModel(type: 'int', name: 'id', defaultValue: '')];

        final parts = RepoSqlHelper.buildSelectParts(
          baseSeq,
          modelProps,
          reqProps: reqProps,
          hasTableName: true,
        );

        expect(parts.cols, equals(r'${Note.colId}, ${Note.colTitle}'));
        expect(parts.where, equals(r'${Note.colId} = @${Note.colId}'));
        expect(parts.params, contains('Note.colId: noteRequest.id,'));
      });
    });

    group('buildInsertParts', () {
      test(''
          'Given model with UUID String id, created_at, and updated_at omitted from reqProps, '
          'When buildInsertParts is called, '
          'Then generates single now preamble, Uuid().v4(), and auto-timestamp parameters'
          '', () {
        const modelProps = [
          PropModel(type: 'String', name: 'id', defaultValue: ''),
          PropModel(type: 'String', name: 'title', defaultValue: ''),
          PropModel(type: 'DateTime', name: 'created_at', defaultValue: ''),
          PropModel(type: 'DateTime', name: 'updated_at', defaultValue: ''),
        ];
        const reqProps = [
          PropModel(type: 'String', name: 'title', defaultValue: ''),
        ];

        final parts = RepoSqlHelper.buildInsertParts(
          baseSeq,
          modelProps,
          reqProps,
          hasTableName: true,
        );

        expect(
          parts.preamble,
          contains('final now = DateTime.now().toUtc().toIso8601String();'),
        );
        expect(
          parts.cols,
          equals(
            r'${Note.colTitle}, ${Note.colId}, ${Note.colCreatedAt}, ${Note.colUpdatedAt}',
          ),
        );
        expect(parts.params, contains('Note.colTitle: noteRequest.title,'));
        expect(parts.params, contains('Note.colId: const Uuid().v4(),'));
        expect(parts.params, contains('Note.colCreatedAt: now,'));
        expect(parts.params, contains('Note.colUpdatedAt: now,'));
      });
    });

    group('buildUpdateParts', () {
      test(''
          'Given nullable update field and auto updated_at in model, '
          'When buildUpdateParts is called, '
          'Then uses COALESCE for nullable field and injects updated_at = now'
          '', () {
        const modelProps = [
          PropModel(type: 'int', name: 'id', defaultValue: ''),
          PropModel(type: 'String', name: 'title', defaultValue: ''),
          PropModel(type: 'DateTime', name: 'updated_at', defaultValue: ''),
        ];
        const reqProps = [
          PropModel(type: 'int', name: 'id', defaultValue: ''),
          PropModel(type: 'String?', name: 'title', defaultValue: ''),
        ];

        final parts = RepoSqlHelper.buildUpdateParts(
          baseSeq,
          modelProps,
          reqProps,
          hasTableName: true,
        );

        expect(
          parts.preamble,
          contains('final now = DateTime.now().toUtc().toIso8601String();'),
        );
        expect(
          parts.setClause,
          equals(
            r'${Note.colTitle} = COALESCE(@${Note.colTitle}, ${Note.colTitle}), ${Note.colUpdatedAt} = @${Note.colUpdatedAt}',
          ),
        );
        expect(parts.keyCol, equals(r'${Note.colId}'));
        expect(parts.params, contains('Note.colUpdatedAt: now,'));
      });
    });

    group('buildReturnMapper', () {
      test(''
          'Given isList true, '
          'When buildReturnMapper is called, '
          'Then maps rows to List<Model>'
          '', () {
        final mapper = RepoSqlHelper.buildReturnMapper(baseSeq);

        expect(
          mapper,
          contains('.map((row) => Note.fromJson(row.toColumnMap()))'),
        );
        expect(mapper, contains('.toList();'));
      });

      test(''
          'Given isList false and canBeNull true, '
          'When buildReturnMapper is called, '
          'Then checks result.isEmpty and returns null'
          '', () {
        const detailSeq = SequenceParam(
          backendName: 'delux_pos',
          backendPath: '/tmp/delux_pos',
          versionName: 'v1',
          featureName: 'note',
          sequenceName: 'get_note_detail',
          action: HttpAction.get,
          routePath: '/notes/<id>',
          isList: false,
          modelName: 'note',
          reqModelName: 'note_detail_request',
        );

        final mapper = RepoSqlHelper.buildReturnMapper(detailSeq);

        expect(mapper, contains('if (result.isEmpty) return null;'));
        expect(
          mapper,
          contains('return Note.fromJson(result.first.toColumnMap());'),
        );
      });
    });
  });
}

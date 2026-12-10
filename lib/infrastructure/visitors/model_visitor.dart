import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import '../../domain/models/prop_model.dart';
import '../text_modifiers/string_extension.dart';

class ModelVisitor extends RecursiveAstVisitor<void> {
  final List<PropModel> props = [];

  // Menyimpan pemetaan nama field dan tipe datanya dari body class
  final Map<String, String> _fieldTypes = {};
  bool _hasProcessedPrimaryConstructor = false;

  bool hasTableName = false;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _fieldTypes.clear();
    _hasProcessedPrimaryConstructor = false;
    hasTableName = false;

    for (final member in node.body.members) {
      if (member is FieldDeclaration) {
        if (member.isStatic) {
          if (member.fields.variables.any(
            (v) => v.name.lexeme == 'tableName',
          )) {
            hasTableName = true;
          }
          continue;
        }
        final type = member.fields.type?.toSource() ?? 'dynamic';
        for (final variable in member.fields.variables) {
          _fieldTypes[variable.name.lexeme] = type;
        }
      }
    }

    super.visitClassDeclaration(node);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    // Abaikan named constructor seperti .fromJson(), .empty(), dll.
    if (node.name != null) {
      return;
    }

    // Abaikan factory constructor private milik Freezed (contoh: const factory Note._())
    // Namun tetap proses factory utama (const factory Note({...}) = _Note)
    if (node.factoryKeyword != null && node.redirectedConstructor == null) {
      return;
    }

    // Cegah duplikasi jika class memiliki lebih dari satu constructor utama
    if (_hasProcessedPrimaryConstructor || node.parameters.parameters.isEmpty) {
      return;
    }

    _hasProcessedPrimaryConstructor = true;
    super.visitConstructorDeclaration(node);

    for (final param in node.parameters.parameters) {
      FormalParameter actualParam = param;
      String type = '';
      String defaultValue = '';

      if (param is DefaultFormalParameter) {
        actualParam = param.parameter;
        if (param.defaultValue != null) {
          defaultValue = param.defaultValue!.toSource();
        }
      }

      if (defaultValue.isEmpty) {
        for (final annotation in param.metadata) {
          if (annotation.name.name == 'Default') {
            final args = annotation.arguments?.arguments;
            if (args != null && args.isNotEmpty) {
              defaultValue = args.first.toSource();
            }
          }
        }
      }

      final identifier = actualParam.name;
      if (identifier == null) continue;

      final fieldName = identifier.lexeme;

      if (actualParam is SimpleFormalParameter) {
        // Umumnya untuk Freezed: required String title
        type = actualParam.type?.toSource() ?? 'dynamic';
      } else if (actualParam is FieldFormalParameter) {
        // Umumnya untuk model biasa: required this.title
        // Ambil tipe langsung jika ditulis, jika tidak ambil dari _fieldTypes
        type =
            actualParam.type?.toSource() ?? _fieldTypes[fieldName] ?? 'dynamic';
      } else if (actualParam is SuperFormalParameter) {
        // Dukungan untuk Dart 3: required super.id
        type =
            actualParam.type?.toSource() ?? _fieldTypes[fieldName] ?? 'dynamic';
      }

      final snakeCaseName = fieldName.snakeCase;

      props.add(
        PropModel(type: type, name: snakeCaseName, defaultValue: defaultValue),
      );
    }
  }
}

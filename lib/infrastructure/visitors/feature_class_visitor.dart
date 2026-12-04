import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class FeatureClassVisitor extends RecursiveAstVisitor<void> {
  final String targetClassName;

  int? classCloseBracketOffset;
  int? returnRouterOffset;
  int? lastFieldEndOffset;

  FeatureClassVisitor({required this.targetClassName});

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.namePart.typeName.lexeme != targetClassName) return;
    classCloseBracketOffset = node.endToken.offset;
    super.visitClassDeclaration(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    lastFieldEndOffset = node.end;
    super.visitFieldDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!node.isGetter || node.name.lexeme != 'router') return;

    final body = node.body;
    if (body is BlockFunctionBody) {
      for (final statement in body.block.statements) {
        if (statement is ReturnStatement) {
          returnRouterOffset = statement.offset;
          break;
        }
      }
    }
  }
}

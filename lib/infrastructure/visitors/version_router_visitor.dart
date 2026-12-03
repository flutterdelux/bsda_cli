import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class VersionRouterVisitor extends RecursiveAstVisitor<void> {
  final String targetClassName;
  int? returnRouterOffset;

  VersionRouterVisitor({required this.targetClassName});

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final name = node.namePart.typeName.lexeme;
    if (name != targetClassName) return;
    super.visitClassDeclaration(node);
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

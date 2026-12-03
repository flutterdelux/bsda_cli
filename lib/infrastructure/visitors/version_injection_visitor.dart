import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class VersionInjectionVisitor extends RecursiveAstVisitor<void> {
  final String targetFunctionName;
  int? bodyCloseBracketOffset;

  VersionInjectionVisitor({required this.targetFunctionName});

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.name.lexeme != targetFunctionName) return;

    final body = node.functionExpression.body;
    if (body is BlockFunctionBody) {
      bodyCloseBracketOffset = body.block.rightBracket.offset;
    }
  }
}

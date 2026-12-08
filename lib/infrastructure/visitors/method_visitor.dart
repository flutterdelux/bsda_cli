import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class MethodVisitor extends RecursiveAstVisitor<void> {
  final String targetClassName;
  final String targetMethodName;

  ({int offset, int end})? methodRange;

  MethodVisitor({
    required this.targetClassName,
    required this.targetMethodName,
  });

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.namePart.typeName.lexeme != targetClassName) return;
    super.visitClassDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.name.lexeme == targetMethodName) {
      methodRange = (offset: node.offset, end: node.end);
    }
  }
}

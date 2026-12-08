import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class FeatureClassVisitor extends RecursiveAstVisitor<void> {
  final String targetClassName;

  int? classCloseBracketOffset;

  FeatureClassVisitor({required this.targetClassName});

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.namePart.typeName.lexeme != targetClassName) return;
    classCloseBracketOffset = node.endToken.offset;
    super.visitClassDeclaration(node);
  }
}

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class FeatureWiringVisitor extends RecursiveAstVisitor<void> {
  final Set<String> targetTypeNames;
  final List<({int offset, int end})> statementRanges = [];

  FeatureWiringVisitor({required this.targetTypeNames});

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    final source = node.toSource();
    final matchesTarget = targetTypeNames.any(
      (typeName) =>
          source.contains('registerLazySingleton<$typeName>') ||
          source.contains('sl<$typeName>'),
    );

    if (matchesTarget) {
      statementRanges.add((offset: node.offset, end: node.end));
    }
    super.visitExpressionStatement(node);
  }
}

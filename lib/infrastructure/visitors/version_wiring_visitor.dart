import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class VersionWiringVisitor extends RecursiveAstVisitor<void> {
  final String versionUpper;
  final String versionLower;
  final List<({int offset, int end})> statementRanges = [];

  VersionWiringVisitor({
    required this.versionUpper,
    required this.versionLower,
  });

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    final source = node.toSource();
    final isDiCall = source.contains('register${versionUpper}Dependencies(');
    final isRouterMount =
        source.contains("'/api/$versionLower'") &&
        source.contains('${versionUpper}Router(');

    if (isDiCall || isRouterMount) {
      statementRanges.add((offset: node.offset, end: node.end));
    }
    super.visitExpressionStatement(node);
  }
}

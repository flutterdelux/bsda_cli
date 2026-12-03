import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class ServerVisitor extends RecursiveAstVisitor<void> {
  final String targetFunctionName;

  int? setupGlobalDiEndOffset;
  int? lastRootRouterStatementEndOffset;
  bool hasVersionDiCall = false;
  bool hasVersionMountCall = false;

  ServerVisitor({this.targetFunctionName = 'main'});

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.name.lexeme != targetFunctionName) return;
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    final expr = node.expression;

    // Deteksi await setupGlobalDependencies(dbService); atau setupGlobalDependencies(dbService);
    final invocation = expr is AwaitExpression
        ? expr.expression
        : expr is MethodInvocation
        ? expr
        : null;

    if (invocation is MethodInvocation) {
      final methodName = invocation.methodName.name;
      final targetName = invocation.target?.toSource();

      if (methodName == 'setupGlobalDependencies') {
        setupGlobalDiEndOffset = node.end;
      }

      if (targetName == 'rootRouter' &&
          (methodName == 'get' || methodName == 'mount')) {
        lastRootRouterStatementEndOffset = node.end;
      }
    }

    super.visitExpressionStatement(node);
  }
}

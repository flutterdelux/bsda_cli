import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class HandlerRouterVisitor extends RecursiveAstVisitor<void> {
  static const _httpMethods = {'get', 'post', 'put', 'patch', 'delete'};

  final String targetClassName;
  final String? targetRoutePath;
  final String? targetHandlerMethod;

  int? classCloseBracketOffset;
  int? returnRouterOffset;

  /// Path yang cocok dengan targetRoutePath atau ditemukan dari targetHandlerMethod
  String? resolvedRoutePath;

  /// Rentang (offset, end) statement route milik targetHandlerMethod (untuk dihapus)
  ({int offset, int end})? targetRouteRange;

  /// List of active HTTP methods (in uppercase) on `router.<method>('<resolvedRoutePath>')`
  final List<String> activeMethodsForPath = [];

  /// The range (offset, end) of `router.all('<resolvedRoutePath>', ...)`, if it already exists
  ({int offset, int end})? existingAllRouteRange;

  HandlerRouterVisitor({
    required this.targetClassName,
    this.targetRoutePath,
    this.targetHandlerMethod,
  }) : resolvedRoutePath = targetRoutePath;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (node.namePart.typeName.lexeme != targetClassName) return;
    classCloseBracketOffset = node.endToken.offset;
    super.visitClassDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!node.isGetter || node.name.lexeme != 'router') return;

    final body = node.body;
    if (body is! BlockFunctionBody) return;

    // Pass 1: Jika targetRoutePath belum diketahui, cari dulu lewat targetHandlerMethod
    if (resolvedRoutePath == null && targetHandlerMethod != null) {
      for (final statement in body.block.statements) {
        if (statement is! ExpressionStatement) continue;
        final expr = statement.expression;
        if (expr is! MethodInvocation || expr.target?.toSource() != 'router') {
          continue;
        }

        final args = expr.argumentList.arguments;
        if (args.length >= 2 &&
            args.first is StringLiteral &&
            args[1].toSource() == targetHandlerMethod &&
            _httpMethods.contains(expr.methodName.name)) {
          resolvedRoutePath = (args.first as StringLiteral).stringValue;
          targetRouteRange = (offset: statement.offset, end: statement.end);
          break;
        }
      }
    }

    // Pass 2: Kumpulkan activeMethodsForPath & existingAllRouteRange untuk resolvedRoutePath
    for (final statement in body.block.statements) {
      if (statement is ReturnStatement) {
        returnRouterOffset = statement.offset;
        break;
      }

      if (resolvedRoutePath == null || statement is! ExpressionStatement) {
        continue;
      }

      final expr = statement.expression;
      if (expr is! MethodInvocation || expr.target?.toSource() != 'router') {
        continue;
      }

      final args = expr.argumentList.arguments;
      if (args.isEmpty || args.first is! StringLiteral) continue;

      final path = (args.first as StringLiteral).stringValue;
      if (path != resolvedRoutePath) continue;

      final methodName = expr.methodName.name;
      if (methodName == 'all') {
        existingAllRouteRange = (offset: statement.offset, end: statement.end);
      } else if (_httpMethods.contains(methodName)) {
        final upper = methodName.toUpperCase();
        if (!activeMethodsForPath.contains(upper)) {
          activeMethodsForPath.add(upper);
        }
        if (targetHandlerMethod != null &&
            args.length >= 2 &&
            args[1].toSource() == targetHandlerMethod) {
          targetRouteRange = (offset: statement.offset, end: statement.end);
        }
      }
    }
  }
}

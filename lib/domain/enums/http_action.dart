import 'package:collection/collection.dart';

enum HttpAction {
  get('get'),
  post('post'),
  put('put'),
  patch('patch'),
  delete('delete');

  final String value;
  const HttpAction(this.value);

  static HttpAction? tryParse(String raw) {
    return HttpAction.values.firstWhereOrNull(
      (e) => e.value == raw.trim().toLowerCase(),
    );
  }
}

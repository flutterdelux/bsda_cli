enum HttpAction {
  get('get'),
  post('post'),
  put('put'),
  patch('patch'),
  delete('delete');

  final String value;
  const HttpAction(this.value);

  static HttpAction fromString(String raw) {
    return HttpAction.values.firstWhere(
      (e) => e.value == raw.trim().toLowerCase(),
      orElse: () => throw FormatException(
        'Invalid action: "$raw". Allowed values: get, post, put, patch, delete.',
      ),
    );
  }
}

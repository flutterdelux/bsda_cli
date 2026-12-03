class BackendParam {
  final String backendName;
  final String backendPath;
  final List<String> roles;

  const BackendParam({
    required this.backendName,
    required this.backendPath,
    this.roles = const ['user'],
  });
}

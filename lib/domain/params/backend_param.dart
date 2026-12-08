class BackendParam {
  final String backendName;
  final String backendPath;
  final List<String> roles;
  final bool withDrb;
  final bool withExample;

  const BackendParam({
    required this.backendName,
    required this.backendPath,
    this.roles = const ['user'],
    this.withDrb = false,
    this.withExample = false,
  });
}

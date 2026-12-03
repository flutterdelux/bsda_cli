import '../helpers/process_service.dart';

class RefreshService {
  final ProcessService _processService;

  const RefreshService({required ProcessService processService})
    : _processService = processService;

  Future<void> refresh(
    String path, {
    required Function(String) onProgress,
  }) async {
    onProgress('Running dart pub get at $path');
    await _processService.run('dart', ['pub', 'get'], path);
  }
}

import 'dart:io';

import 'package:path/path.dart' as p;

import '../../core/constants/cli_info.dart';
import 'env_loader_service.dart';
import 'helpers/file_service.dart';
import 'helpers/process_service.dart';

typedef DoctorCheckItem = ({
  String title,
  bool passed,
  String detail,
  bool isWarning,
});

class DoctorService {
  final ProcessService _processService;
  final FileService _fileService;
  final EnvLoaderService _envLoaderService;

  const DoctorService({
    required ProcessService processService,
    required FileService fileService,
    required EnvLoaderService envLoaderService,
  }) : _processService = processService,
       _fileService = fileService,
       _envLoaderService = envLoaderService;

  Future<List<DoctorCheckItem>> runDiagnostics({
    required String workingDir,
  }) async {
    final results = <DoctorCheckItem>[];

    // 1. Dart SDK
    results.add(
      await _checkCommand(
        title: 'Dart SDK',
        executable: 'dart',
        args: ['--version'],
        workingDir: workingDir,
        hint: 'Install Dart SDK from https://dart.dev',
      ),
    );

    // 2. Docker CLI & Daemon
    results.add(
      await _checkCommand(
        title: 'Docker Runtime (Daemon)',
        executable: 'docker',
        args: ['info', '--format', '{{.ServerVersion}}'],
        workingDir: workingDir,
        hint: 'Start Docker Desktop or run "colima start".',
      ),
    );

    // 3. Hurl CLI (untuk bsda hurl)
    results.add(
      await _checkCommand(
        title: 'Hurl CLI',
        executable: 'hurl',
        args: ['--version'],
        workingDir: workingDir,
        hint: 'Install Hurl (e.g., "brew install hurl") to run "bsda hurl".',
        isOptional: true,
      ),
    );

    // 4. Project Workspace Check (jika berada di dalam proyek BSDA)
    final configPath = p.join(
      workingDir,
      CliInfo.bsdaDirName,
      CliInfo.configFileName,
    );
    if (await _fileService.exists(configPath)) {
      results.add((
        title: 'BSDA Workspace',
        passed: true,
        detail: 'Detected (${CliInfo.bsdaDirName}/${CliInfo.configFileName})',
        isWarning: false,
      ));

      results.addAll(await _checkProjectEnv(workingDir));
    } else {
      results.add((
        title: 'BSDA Workspace',
        passed: true,
        detail: 'Not inside a BSDA project directory (global check only).',
        isWarning: true,
      ));
    }

    return results;
  }

  Future<DoctorCheckItem> _checkCommand({
    required String title,
    required String executable,
    required List<String> args,
    required String workingDir,
    required String hint,
    bool isOptional = false,
  }) async {
    try {
      final result = await _processService.run(executable, args, workingDir);
      // final firstLine = result.stdout
      //     .toString()
      //     .trim()
      //     .split('\n')
      //     .firstWhere((l) => l.trim().isNotEmpty, orElse: () => 'Available');
      // return (title: title, passed: true, detail: firstLine, isWarning: false);

      final rawLine = result.stdout
          .toString()
          .trim()
          .split('\n')
          .firstWhere((l) => l.trim().isNotEmpty, orElse: () => 'Available');
      final cleanDetail = rawLine.split(' (').first.trim();
      return (
        title: title,
        passed: true,
        detail: cleanDetail,
        isWarning: false,
      );
    } catch (_) {
      return (
        title: title,
        passed: isOptional,
        detail: 'Not found or not running. $hint',
        isWarning: isOptional,
      );
    }
  }

  Future<List<DoctorCheckItem>> _checkProjectEnv(String workingDir) async {
    final items = <DoctorCheckItem>[];
    final envPath = p.join(workingDir, '.env');

    if (!await _fileService.exists(envPath)) {
      items.add((
        title: 'Environment (.env)',
        passed: false,
        detail: 'Missing .env file. Copy from .env.example.',
        isWarning: false,
      ));
      return items;
    }

    final envVars = await _envLoaderService.loadFromFile(envPath);
    const requiredKeys = [
      'PORT',
      'DB_HOST',
      'DB_PORT',
      'DB_NAME',
      'DB_USER',
      'DB_PASSWORD',
      'JWT_SECRET',
    ];
    final missingKeys = requiredKeys
        .where((k) => (envVars[k] ?? '').trim().isEmpty)
        .toList();

    if (missingKeys.isNotEmpty) {
      items.add((
        title: 'Environment (.env)',
        passed: false,
        detail: 'Missing required keys: ${missingKeys.join(', ')}',
        isWarning: false,
      ));
    } else {
      items.add((
        title: 'Environment (.env)',
        passed: true,
        detail: 'All required keys configured',
        isWarning: false,
      ));
    }

    // Cek apakah database PostgreSQL dapat dijangkau pada DB_HOST:DB_PORT
    final dbHost = envVars['DB_HOST'] ?? 'localhost';
    final dbPort = int.tryParse(envVars['DB_PORT'] ?? '') ?? 5432;
    final dbReachable = await _isPortReachable(dbHost, dbPort);
    items.add((
      title: 'PostgreSQL Connection ($dbHost:$dbPort)',
      passed: true,
      detail: dbReachable
          ? 'Reachable & accepting connections'
          : 'Not reachable yet (run "docker compose up -d postgres_db")',
      isWarning: !dbReachable,
    ));

    return items;
  }

  Future<bool> _isPortReachable(String host, int port) async {
    try {
      final socket = await Socket.connect(
        host,
        port,
        timeout: const Duration(milliseconds: 500),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}

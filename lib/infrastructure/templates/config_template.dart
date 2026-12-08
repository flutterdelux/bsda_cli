import '../../core/constants/cli_info.dart';
import '../../domain/params/backend_param.dart';

abstract final class ConfigTemplate {
  static String buildConfig({required String backendName}) {
    return '''
name: $backendName
bsda_cli: "${CliInfo.version}"
dart_sdk: ${CliInfo.dartSdk}
''';
  }

  static String buildRun(BackendParam backend) {
    return '''
#!/bin/bash
set -e
''';
  }

  static String buildRunExample(BackendParam backend) {
    return '''
#!/bin/bash
set -e

bsda gen \\
    --ver v1
bsda gen \\
    --ver v1 \\
    -f note

# Domain Model
bsda gen \\
    --ver v1 \\
    -f note \\
    --model note \\
    -p "int:id" \\
    -p "String:title" \\
    -p "String:content" \\
    -p "DateTime:created_at" \\
    -p "DateTime:updated_at" \\
    --table notes

# 1. Create (dijalankan pertama agar menangkap {{note_id}})
bsda gen \\
    --ver v1 \\
    -f note \\
    --model note_create_request \\
    -p "String:title" \\
    -p "String:content"
bsda gen \\
    --ver v1 \\
    -f note \\
    --seq create_note \\
    --act post \\
    --path "/notes" \\
    --model note \\
    --req note_create_request \\
    --hurl

# 2. List
bsda gen \\
    --ver v1 \\
    -f note \\
    --seq get_note_list \\
    --act get \\
    --list \\
    --path "/notes" \\
    --model note \\
    --hurl

# 3. Detail
bsda gen \\
    --ver v1 \\
    -f note \\
    --model note_detail_request \\
    -p "int:id"
bsda gen \\
    --ver v1 \\
    -f note \\
    --seq get_note_detail \\
    --act get \\
    --path "/notes/<id>" \\
    --model note \\
    --req note_detail_request \\
    --hurl

# 4. Update
bsda gen \\
    --ver v1 \\
    -f note \\
    --model note_update_request \\
    -p "int:id" \\
    -p "String:title" \\
    -p "String:content"
bsda gen \\
    --ver v1 \\
    -f note \\
    --seq update_note \\
    --act put \\
    --path "/notes/<id>" \\
    --model note \\
    --req note_update_request \\
    --hurl

# 5. Delete
bsda gen \\
    --ver v1 \\
    -f note \\
    --model note_delete_request \\
    -p "int:id"
bsda gen \\
    --ver v1 \\
    -f note \\
    --seq delete_note \\
    --act delete \\
    --path "/notes/<id>" \\
    --req note_delete_request \\
    --hurl

bsda drb
bsda fix-import

bsda gen -m create_notes_table
''';
  }
}

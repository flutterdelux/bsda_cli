---
title: bsda gen
---

# `bsda gen`

Generates an API version, feature, model, handler-service-repository sequence, or timestamped SQL migration. The flags select one generation mode per invocation.

### Workspace Guard and Naming

- Run workspace generation from the backend root containing `.bsda/config.yaml`.
- Version names must be `v` followed by a number (for example, `v1`).
- Feature, sequence, model, property, table, and migration names must use lowercase `snake_case`.

## Generate an API version

```bash
bsda gen --ver v1
```

Creates the version foundation used by its features.

### What Happens

1. Validates the version name and checks that the version does not already exist.
2. Creates `lib/src/v1/` with the version router, dependency-injection file, and library entry point.
3. Attempts to import, register, and mount the version in `bin/server.dart`.
4. Skips server wiring if `bin/server.dart` is not present and reports the skipped operation.

### Rerun Behavior

- If `lib/src/v1/` already exists, generation stops before writing version files.
- A failure during file creation or server wiring is not rolled back; inspect the operation report and working-tree diff before retrying.

## Generate a feature

```bash
bsda gen --ver v1 -f note
```

The target version must exist and the feature must not.

### What Happens

1. Validates the feature name and checks the target version and feature directories.
2. Creates repository, service, and handler skeleton files under `lib/src/<version>/<feature>/`.
3. Adds the feature to the version DI and router files when those files are available.
4. Creates `test/hurl/<version>/<feature>.hurl` if it is missing; an existing Hurl file is preserved.

### Rerun Behavior

- If the feature directory already exists, generation is rejected.
- Existing feature Hurl content is not overwritten.
- A failure during wiring can leave the generated skeleton in place; inspect the report and diff before continuing.

## Generate a model

```bash
bsda gen --ver v1 -f note --model note \
  -p 'int:id' \
  -p 'String:title' \
  -p 'String:content' \
  -p 'DateTime:created_at' \
  -p 'DateTime:updated_at' \
  --table notes
```

### Options

- `--ver <version>`: existing API version.
- `-f, --feature <feature>`: existing feature within that version.
- `--model <name>`: generated model name.
- `-p, --prop <type>:<name>[:default]`: property declaration; repeat for each property. At least one property is required.
- `--table <table>`: optional database table name; adds table and column constants to the model.

### Workspace Guard

The selected version and feature must already exist in the current BSDA workspace.

### What Happens

1. Parses the repeated property definitions and validates model, table, and property names.
2. Writes `lib/src/<version>/<feature>/models/<model>.dart` using Freezed and JsonSerializable conventions.
3. Adds table/column constants when `--table` is provided and converter imports when supported types require them.

### Rerun Behavior

- Existing model files are never overwritten; generation returns an error.
- This command does not run build_runner. Run `bsda drb` to create generated companion files.
- Property types/defaults are inserted into Dart source; they must be valid Dart syntax/expressions.

## Generate a sequence

```bash
bsda gen --seq create_note --act post --path /notes \
  -f note --ver v1 --model note --req note_create_request --hurl
```

### Options

- `--seq <name>`: generated sequence method name.
- `--act <get|post|put|patch|delete>`: required HTTP method.
- `--path <route>`: required route. A leading `/` is added when omitted; use `<id>` for a path parameter.
- `-f, --feature <feature>` and `--ver <version>`: existing feature and version.
- `--list`: mark the result as a list; requires `--model`.
- `--model <model>`: optional return/domain model. GET requires it. The model file must exist.
- `--req <request_model>`: request model. POST, PUT, and PATCH require it. DELETE also requires it when `--model` is supplied.
- `--hurl`: generate or update the sequence test block in `test/hurl/<version>/<feature>.hurl`.

### Model Combination Rules

- List responses require a return model.
- GET requires a return model.
- POST, PUT, and PATCH require a request model.
- DELETE with a return model also requires a request model to filter rows.

### Workspace Guard

The selected version and feature must already exist. Any model or request model named by the command must exist under that feature's `models/` directory.

### What Happens

1. Reads properties from the selected return/request models.
2. Adds a repository operation and any required imports.
3. Adds a matching service method that delegates to the repository.
4. Adds a handler method, route, and response/request wiring.
5. Formats modified Dart files.
6. If `--hurl` is set, creates or updates the feature Hurl file with sample request data.

### Generated Hurl Behavior

| Request | Expected status |
| --- | ---: |
| POST | 201 |
| GET, PUT, PATCH | 200 |
| DELETE without a return model | 204 |
| DELETE with a return model | 200 |

- An `id` route parameter uses the captured `<feature>_id` value.
- If a matching `# @seq: <sequence>` block exists, it is replaced; otherwise, the new block is appended.

### Rerun Behavior

- Existing sequence methods/routes are generally skipped rather than duplicated.
- Generation updates several files sequentially and has no rollback. After an error, inspect the operation report and `git diff` before retrying.

## Generate a migration file

```bash
bsda gen -m create_notes_table
```

### Options and Workspace Guard

- `-m, --migration <name>`: required lowercase `snake_case` migration name.
- Requires the current workspace (`.bsda/config.yaml`); no version or feature is required.

### What Happens

1. Creates the `migrations/` directory if it does not exist.
2. Creates `migrations/<UTC timestamp to seconds>_<name>.sql` with a comment header.

### Rerun Behavior

- Migration generation does not apply SQL. Edit the file, then run `bsda migrate`.
- A same-name invocation within the same second can resolve to the same filename and overwrite it; verify the generated filename before generating duplicates.

## Invalid combinations

Choose one mode per invocation. Examples include `--ver` alone for a version, `--ver` with `-f` for a feature, and `--seq` with the required action/path/version/feature for a sequence. If flags select multiple modes or do not satisfy a mode's required options, the CLI prints the supported usage forms.

---
title: bsda gen
---

# `bsda gen`

Generates an API version, feature, model, handler-service-repository sequence, timestamped SQL migration, or named SQL seed. The flags select one generation mode per invocation.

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

The selected version and feature must already exist. During sequence generation, `SequenceService` resolves the return model path as follows:

1. Check `lib/src/<version>/<feature>/models/<model>.dart`.
2. If the feature file does not exist, check `lib/src/shared/models/<model>.dart`.
3. If both are missing, stop generation with an error.

If the same return model exists in both locations, the feature-local file wins. `--req` remains feature-scoped and must exist at `lib/src/<version>/<feature>/models/<request_model>.dart`; it is not searched in `shared/models/`.

### What Happens

1. Resolves the return model using the feature-first/shared-fallback rule and resolves the request model inside the feature.
2. Reads properties from the resolved model files.
3. Adds a repository operation and imports the resolved model paths.
4. Adds a matching service method that delegates to the repository, with imports for the resolved model paths.
5. Adds a handler method, route, and request wiring; request-model imports remain feature-local.
6. Formats modified Dart files.
7. If `--hurl` is set, creates or updates the feature Hurl file with sample request data.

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

## Generate a seed file

```bash
bsda gen --seed initial_roles
```

### Options and Workspace Guard

- `--seed <name>`: required lowercase `snake_case` seed name.
- Run from the backend root containing `.bsda/config.yaml`.

### What Happens

1. Creates the `seeds/` directory if it does not exist.
2. Creates `seeds/<seed_name>.sql` with a comment header.

### Rerun Behavior and Safety

- Existing same-name seed files are not overwritten.
- Generation only creates a file; it does not run the seed.
- Keep credentials and password hashes out of committed SQL files. Use environment-driven application code for credential bootstrap/reset workflows that require dynamic password hashing.
- Seeds are tracked and applied once by `bsda seed`; add a corrective seed rather than editing one that has already been applied.

## Invalid combinations

Choose one mode per invocation. Examples include `--ver` alone for a version, `--ver` with `-f` for a feature, and `--seq` with the required action/path/version/feature for a sequence. If flags select multiple modes or do not satisfy a mode's required options, the CLI prints the supported usage forms.

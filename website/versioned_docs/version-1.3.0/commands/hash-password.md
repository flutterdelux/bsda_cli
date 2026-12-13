---
title: bsda hash-password
---

# bsda hash-password

Generates a cryptographically secure PBKDF2-HMAC-SHA256 password hash using your backend workspace's `bin/hash_password.dart` runner. This is primarily used to produce hashed credentials for SQL seeders (such as initial superadmin or owner accounts) without storing plaintext passwords.

## Workspace Guard

Must be executed inside a BSDA workspace root directory where `.bsda/config.yaml` and `bin/hash_password.dart` are present. If executed outside a valid workspace, the command aborts immediately with an error.

## Usage

```bash
bsda hash-password "<plain_password>"
```

### Arguments

| Argument | Required | Description |
| :--- | :--- | :--- |
| `<plain_password>` | Yes | The plaintext password to hash. Wrap passwords containing spaces or special shell characters (such as `!`, `$`, `&`) in double quotes. |

### Example

```bash
bsda hash-password "SuperAdmin123!"
```

Example output:

```text
✓ Password hash generated successfully:
pbkdf2-sha256i=1000009xK2v8...==mP8wQ1...==
```

You can then paste the resulting `$pbkdf2-sha256$...` string directly into your `seeds/*.sql` file for the `password_hash` column.

### What Happens

1. **Validates Workspace & Arguments**: Verifies that `.bsda/config.yaml` and `bin/hash_password.dart` exist, and ensures exactly one non-empty password argument is provided.
2. **Runs Workspace Hasher**: Executes `dart run bin/hash_password.dart "<plain_password>"` inside the backend project directory so the generated hash uses the exact `PasswordHasher` configuration of your application.
3. **Outputs Encoded Hash**: Prints the formatted PHC string (`$pbkdf2-sha256$i=100000$<salt>$<hash>`) ready to be copied.

### Security Tip

Because `<plain_password>` is passed as a CLI argument, your terminal shell may record it in command history (`~/.zsh_history` or `~/.bash_history`). Prefix the command with a leading space when hashing sensitive production credentials (for example, ` bsda hash-password "..."`) if your shell has `HIST_IGNORE_SPACE` enabled.

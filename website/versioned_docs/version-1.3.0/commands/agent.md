---
title: bsda agent
---

# bsda agent

Downloads and synchronizes the official BSDA architecture and CLI documentation bundles into your backend workspace so IDE AI agents (Cursor, Windsurf, GitHub Copilot, Claude Code, etc.) can follow BSDA rules accurately.

## Workspace Guard

Must be executed inside a BSDA workspace root directory where `.bsda/config.yaml` is present. If executed outside, the command will abort immediately with an error.

## Usage

```bash
bsda agent
```

Fetches the latest architecture and CLI reference bundles from GitHub Releases and installs them into the workspace root.

### What Happens

1. **Validates Arguments**: Ensures no extra positional arguments are supplied (`bsda agent` takes no additional arguments).
2. **Downloads Documentation Bundles**:
   - **Architecture Bundle (`bsda-agent-bundle.zip`)**: Fetches `AGENTS.md` and the official BSDA architectural specifications (`.bsda/architecture/`).
   - **CLI Reference Bundle (`bsda-cli-doc-bundle.zip`)**: Fetches the live CLI command reference documentation (`.bsda/cli/`).
3. **Refreshes Local Directories**: Removes existing `.bsda/architecture/` and `.bsda/cli/` folders if present, then extracts the updated files cleanly into the workspace root.
4. **Updates Root `.gitignore`**: Safely appends `.bsda/architecture/` and `.bsda/cli/` to the workspace root `.gitignore` (creating the file if missing) so downloaded reference files do not clutter repository commits.
5. **Operation Report**: Displays a structured terminal summary detailing all created, skipped, and injected files.

### Generated Workspace Structure

```text
your_backend/
├── AGENTS.md                  # Universal AI agent entry point
├── .gitignore                 # Updated with .bsda/architecture/ and .bsda/cli/
└── .bsda/
    ├── architecture/          # Layer boundaries (handler/service/repository), naming conventions, and guides
    └── cli/                   # CLI command flags, options, and usage examples
```

### Rerun Behavior

- **Safe & Idempotent**: Running `bsda agent` again refreshes `.bsda/architecture/` and `.bsda/cli/` with the latest official documentation without duplicating `.gitignore` entries.
- **Network Requirement**: Requires an active internet connection to download the release archives from GitHub; if the download fails, the command halts and reports an error.

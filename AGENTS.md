# delve.fish

Delve picks a tool by file extension so the same Fish commands work across languages.

- When changing a command in `functions/`, keep its usage text, Fish completions in `completions/`, and `README.md` in sync.
- When adding file types or changing tools, update the support table in `README.md`.
- In `devel-world/`, preserve the intentional formatting, lint, and type errors in `unformatted.*`, `unlinted.*`, and `unchecked.*`.

## Development

- Put shared development commands and tool versions in `mise.toml` and update `mise.lock` with `mise lock` when tools change.
- Run `mise run format` before `mise run lint`.
- Run `mise run test` for unit tests. Each command has a matching file in `tests/unit/` and uses stand-ins for external tools.
- Verify real tools with the relevant recipes in `devel-world/` (`just --list` there). They use this checkout, while your Fish session may load an installed copy.
- For commands that accept both files and stdin, exercise both paths when changing how they handle input.

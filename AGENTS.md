# delve.fish

Delve picks a tool by file extension so the same Fish commands work across languages.

- When changing a command in `functions/`, keep its usage text, Fish completions in `completions/`, and `README.md` in sync.
- When adding file types or changing tools, update the support table in `README.md`.
  Keep command descriptions focused on usage and results.
  Leave out implementation details and lists of supported languages or tools.
- In `devel-world/`, preserve the intentional formatting, lint, and type errors in `unformatted.*`, `unlinted.*`, and `unchecked.*`.

## Conventions

- Follow semantic-release's Angular commit conventions: `feat: ...` for features, `fix: ...` for bug fixes, and `docs: ...` for documentation.
  Describe breaking changes in a `BREAKING CHANGE:` footer.
- Use full `--long` CLI flags in project code, tests, and recipes when available, except when testing a short alias.
- Use `-e` in CLI hints and README examples and show both `-e` and `--extension` in usage text.
- Preserve the upstream template's contributing instructions and GitHub Actions workflows when applying project conventions.
- Keep each autoloadable Fish function in a matching file in `functions/`.
- Group extensions that share behavior in a named list such as `tmp_extensions` and use `contains` to set the flag once.
  Keep tool-specific arguments, file placement, and exit status handling in the corresponding `case` blocks.
- Use `--function` for function-scoped variables, including `read` destinations.
  Use `--local` for block-scoped variables.
- Quote scalars as `"$var"` so they pass one argument even when unset.
  Leave lists such as `$argv` unquoted when each element is a separate argument.
- Use `if $flag` only when every path sets the flag to `true` or `false` before use.
  Quote it when passing it as an argument.

## Development

- Put shared development commands and tool versions in `mise.toml` and update `mise.lock` with `mise lock` when tools change.
- Run `mise run format` before `mise run lint`.
- Run `mise run test` for both suites. Use stand-ins in `tests/unit/` and real tools in `tests/integration/`. Keep one test file per command in each suite.
- Copy playground fixtures to Fishtape's `$TMPDIR` before running commands that modify files.
- Verify real tools with the relevant recipes in `devel-world/` (`just --list` there). They use this checkout, while your Fish session may load an installed copy.
- For commands that accept both files and stdin, exercise both paths when changing how they handle input.

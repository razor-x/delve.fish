# Project conventions

- Put shared development commands and tool versions in `mise.toml` and update `mise.lock` with `mise lock` when tools change.
- Run `mise run format` before `mise run lint`.
- Run `mise run test` and `mise run build` separately, as CI does.
- Check what the tasks run before reporting test or build coverage.

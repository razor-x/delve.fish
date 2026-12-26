# delve.fish

[![GitHub Actions](https://github.com/razor-x/delve.fish/actions/workflows/check.yml/badge.svg)](https://github.com/razor-x/delve.fish/actions/workflows/check.yml)

I am Delver. I know how format, lint, fix, check, compile, run all the code.

Delve gives you the same Fish commands across languages.
It picks a tool from the file extension,
so `format python/main.py` runs Ruff and `format go/main.go` runs `gofmt`.
Only the tools you use need to be on your `PATH`.

## Installation

Use Fisher for interactive Fish sessions and mise for agent use.
Install both if you use Delve interactively and through agents.

### Interactive Fish

Install with [Fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install razor-x/delve.fish
```

This installs `delve`, the standalone commands, and Fish completions.
No PATH changes are needed.
Fish completes subcommands, options, extensions, and filenames.

### Agents and other shells

With Fish installed, install the executable through [mise]:

```sh
mise use --global github:razor-x/delve.fish
```

Agents need the executable on PATH; Fisher installs Fish functions instead.
The executable works from any shell but has no Bash or Zsh completions.
Run `delve` or `delve --help` to see the available commands.

```sh
delve format main.py
delve run main.py
```

### Manual installation

With Fish installed, clone the repository:

```sh
git clone https://github.com/razor-x/delve.fish.git
```

Or download and extract the latest release:

```sh
mkdir --parents delve.fish
gh release download --repo razor-x/delve.fish --pattern delve.fish.tar.gz --dir delve.fish
tar --extract --gzip --file delve.fish/delve.fish.tar.gz --directory delve.fish
```

Either option gives you a `delve.fish/bin` directory to add to PATH:

```sh
export PATH="$PWD/delve.fish/bin:$PATH"
delve
```

To keep it available in new shells, add the absolute path to `delve.fish/bin`
to your shell's PATH configuration.

## Agent instructions

Copy the version for your shell into `AGENTS.md` or an equivalent instructions file.

### Fish as your interactive shell

```markdown
### Shell and development tools

I use Fish shell.
The agent's shell may not be fish.
Write user-facing commands for Fish regardless of `$SHELL`.

Use established project commands when available.
Otherwise, use Delve for formatting, linting, fixing, checking,
compiling, running code, starting REPLs, and serving files.

- Run `delve --help` to discover available commands.
- When executing Delve commands, use `delve <command>`.
- When showing me Delve commands, use the standalone Fish functions
  provided by Fisher (e.g., `format main.py` and `run main.py`).

Format every file you create or modify and run relevant checks
before reporting completion.
This includes Markdown you generate or edit, one-line scripts, and examples.

If a tool fails or is unavailable, report what prevented its use.
```

### Any other interactive shell

```markdown
### Shell and development tools

Use established project commands when available.
Otherwise, use Delve for formatting, linting, fixing, checking,
compiling, running code, starting REPLs, and serving files.

- Run `delve --help` to discover available commands.
- Use `delve <command>` both when executing Delve commands and when
  showing them to me (e.g., `delve format main.py` and `delve run main.py`).

Format every file you create or modify and run relevant checks
before reporting completion.
This includes Markdown you generate or edit, one-line scripts, and examples.

If a tool fails or is unavailable, report what prevented its use.
```

## Commands

All commands below are available as `delve COMMAND`, such as `delve format`.
Fisher also installs each command as a standalone Fish function.

The examples use files from the [devel-world playground](devel-world/).
Run them from that directory with Delve loaded in Fish.

For `format`, `lint`, `fix`, `check`, and `run`,
use `-e EXT` or `--extension EXT` to override the file extension.
When reading from stdin, provide the extension instead of a filename.

### `format`

Preview formatted code by reading from stdin,
or pass a filename to edit it in place.

In Markdown, Delve also formats fenced code blocks tagged with a supported file extension
or a language name such as `python` or `javascript`.
Delve leaves the contents of unrecognized and untagged blocks unchanged.

```fish
format -e py < python/unformatted.py
format python/unformatted.py
```

### `lint`

Report lint issues without changing the file.

```fish
lint python/unlinted.py
```

### `fix`

Apply the linter's automatic fixes in place.
With stdin, `fix` prints the corrected source instead.

```fish
fix python/unlinted.py
fix -e go < go/unlinted.go
```

### `check`

Run a syntax checker, type checker, or static analyzer on a file or stdin.

```fish
check python/unchecked.py
check -e c < c/unchecked.c
```

### `compile`

Build an executable or browser bundle next to the source file.

```fish
compile c/main.c
compile javascript/index.js
```

The first command creates `c/main`.
Go follows the same naming convention.
The second creates `javascript/index.dist.js` and `javascript/index.html`.
TypeScript, JSX, and TSX produce the same pair of files.

### `run`

Run a program.
Any arguments after the filename go to the program.

```fish
run python/main.py
```

### `repl`

Start an interactive session by extension, or pass a file to load it first.
For `.bash`, `.sh`, `.zsh`, `.clj`, and `.php`, pass only the extension.

```fish
repl py
repl python/lib.py
```

### `serve`

Serve files of any type from the current directory with Caddy.
The default address is `:8080`.
To listen only on the local machine, specify a loopback address:

```fish
serve --listen 127.0.0.1:8080
```

## Supported file types and required tools

| Extension | `format` | `lint` | `fix` | `check` | `compile` | `run` | `repl` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `.bash` | `shfmt` | `shellcheck` | - | `bash` | - | `bash` | `bash` |
| `.c` | `clang-format` | - | - | `clang-check` | `clang` | `clang` | - |
| `.clj` | `cljfmt` | `clj-kondo` | - | - | - | - | `lein` |
| `.css` | `biome` | `biome` | `biome` | - | - | - | - |
| `.fish` | `fish_indent` | - | - | `fish` | - | `fish` | `fish` |
| `.go` | `gofmt` | `golangci-lint` | `golangci-lint` | `go` | `go` | `go` | - |
| `.graphql`, `.json`, `.jsonc` | `biome` | `biome` | - | - | - | - | - |
| `.html` | `biome` | - | - | - | - | - | - |
| `.js` | `biome` | `biome` | `biome` | `node` | `bun` | `bun` | `deno` |
| `.jsx` | `biome` | `biome` | `biome` | - | `bun` | `bun` | - |
| `.lua` | `stylua` | `selene` | - | `luac` | - | `lua` | `lua` |
| `.md` | `rumdl` | `rumdl` | `rumdl` | - | - | - | - |
| `.php` | `mago` | `mago` | `mago` | `mago` | - | `php` | `php` |
| `.py` | `ruff` | `ruff` | `ruff` | `pyright` | - | `python` | `bpython` |
| `.rb` | `rubocop` | `rubocop` | `rubocop` | `ruby` | - | `ruby` | `pry` |
| `.sh` | `shfmt` | `shellcheck` | - | `bash` | - | `bash` | `sh` |
| `.toml` | `tombi` | `tombi` | - | - | - | - | - |
| `.ts` | `biome` | `biome` | `biome` | `tsc` | `bun` | `bun` | `deno` |
| `.tsx` | `biome` | `biome` | `biome` | `tsc` | `bun` | `bun` | - |
| `.yaml`, `.yml` | `biome` | - | - | - | - | - | - |
| `.zsh` | `shfmt` | - | - | `zsh` | - | `zsh` | `zsh` |

## Development and Testing

### Quickstart

```
$ git clone https://github.com/razor-x/delve.fish.git
$ cd delve.fish
$ mise trust
$ mise install
```

Primary development tasks are defined in `mise.toml`.
View them with

```
$ mise tasks
```

### Source Code

The [source code] is hosted on GitHub.
Clone the project with

```
$ git clone https://github.com/razor-x/delve.fish.git
```

[source code]: https://github.com/razor-x/delve.fish

### Requirements

You will need [mise].

Install the development dependencies with

```
$ mise install
```

[mise]: https://mise.jdx.dev/getting-started.html

### Tests

Lint code with

```
$ mise run lint
```

Format code with

```
$ mise run format
```

Run all [Fishtape](https://github.com/jorgebucaran/fishtape) tests,
one suite, or a single file:

```
$ mise run test
$ mise run test:unit
$ mise run test:integration
$ mise run test tests/unit/format.fish
```

Unit tests use stand-ins for external tools.
Integration tests run real tools on [devel-world](devel-world/) examples.

### Publishing

Push a new tag to create a GitHub release with generated release notes.
Use a `v`-prefixed [SemVer] tag such as `v1.2.3-rc.1` for a prerelease.

[SemVer]: https://semver.org/

#### Automatic

Create the first release manually with a tag such as `v0.1.0`.
New versions are released automatically with [semantic-release]
as long as commits follow the [Angular Commit Message Conventions].

[Angular Commit Message Conventions]: https://semantic-release.gitbook.io/semantic-release/#commit-message-format
[semantic-release]: https://semantic-release.gitbook.io/semantic-release/

#### Manual

Publish a new version by triggering a [version workflow_dispatch on GitHub Actions].
Set the `version` input to an explicit tag name or to `major`, `minor`, or `patch`.
These increments use the highest stable `v`-prefixed SemVer tag on the selected branch.

This may be done on the web or using the [GitHub CLI] with

```
$ gh workflow run version.yml --raw-field version=<version>
```

[GitHub CLI]: https://cli.github.com/
[version workflow_dispatch on GitHub Actions]: https://github.com/razor-x/delve.fish/actions?query=workflow%3Aversion

## GitHub Actions

GitHub Actions dependencies are pinned in the [Actions lockfile].

[Actions lockfile]: https://docs.github.com/en/actions/how-tos/secure-your-work/lock-workflow-dependencies

### Secrets for Optional GitHub Actions

The version and format GitHub actions require a user with write access to the repository.
Set these additional secrets to enable the actions:

- `GH_TOKEN`: A personal access token for the user.
- `GIT_USER_NAME`: The name to set for Git commits.
- `GIT_USER_EMAIL`: The email to set for Git commits.
- `GPG_PRIVATE_KEY`: The [GPG private key].
- `GPG_PASSPHRASE`: The GPG key passphrase.

[GPG private key]: https://github.com/marketplace/actions/import-gpg#prerequisites

## Contributing

Please submit and comment on bug reports and feature requests.

To submit a patch:

1. Fork it (<https://github.com/razor-x/delve.fish/fork>).
1. Create your feature branch (`git checkout -b my-new-feature`).
1. Make changes.
1. Commit your changes (`git commit -am 'Add some feature'`).
1. Push to the branch (`git push origin my-new-feature`).
1. Create a new Pull Request.

## License

This project is licensed under the MIT license.

## Warranty

This software is provided by the copyright holders and contributors "as is" and
any express or implied warranties, including, but not limited to, the implied
warranties of merchantability and fitness for a particular purpose are
disclaimed.
In no event shall the copyright holder or contributors be liable for
any direct, indirect, incidental, special, exemplary, or consequential damages
(including, but not limited to, procurement of substitute goods or services;
loss of use, data, or profits; or business interruption) however caused and on
any theory of liability, whether in contract, strict liability, or tort
(including negligence or otherwise) arising in any way out of the use of this
software, even if advised of the possibility of such damage.

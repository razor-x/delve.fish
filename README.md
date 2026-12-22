# delve.fish

[![GitHub Actions](https://github.com/razor-x/delve.fish/actions/workflows/check.yml/badge.svg)](https://github.com/razor-x/delve.fish/actions/workflows/check.yml)

I am Delver. I know how format, lint, fix, check, compile, run all the code.

## Description

TODO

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

Run tests with

```
$ mise run test
```

Build the project with

```
$ mise run build
```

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

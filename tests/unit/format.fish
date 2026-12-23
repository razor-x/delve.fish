source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args rumdl
functions --copy print_args ruff
functions --copy print_args shfmt
functions --copy print_args tombi
touch config.toml

test_filter_errors format formatter
@test 'format writes Markdown with an extension override' "$(invoke format --extension md input)" = 'fmt|--silent|--|input'
@test 'format reads Markdown from stdin' "$(invoke format --extension md)" = 'fmt|--silent|--|-'
@test 'format preserves spaces in filenames' "$(invoke format 'my file.py')" = 'format|my file.py'
@test 'format accepts an extension override' "$(invoke format --extension py input)" = 'format|input'
@test 'format reads Python from stdin' "$(invoke format --extension .py)" = 'format|--stdin-filename|tmp.py|-'
@test 'format uses Zsh for an extension override' "$(invoke format --extension zsh input)" = '--language-dialect|zsh|--write|input'
@test 'format passes TOML files to Tombi' "$(invoke format config.toml)" = 'format|config.toml'
@test 'format reads TOML from stdin' "$(invoke format --extension toml)" = 'format|-'

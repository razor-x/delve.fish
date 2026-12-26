source (status dirname)/../helpers.fish; or exit 1

function rumdl
    print_args $argv[1..3] $argv[5..] >rumdl_args
    echo "$argv[-1]" >rumdl_file
    echo formatted >"$argv[-1]"
end
functions --copy print_args ruff
functions --copy print_args shfmt
functions --copy print_args tombi
touch config.toml

test_filter_errors format formatter
format --extension md input
@test 'format writes Markdown with an extension override' "$(string collect <rumdl_args)" = 'fmt|--silent|--config|--|input'
@test 'format reads Markdown from stdin' "$(format --extension md <input)" = formatted
set markdown_file (string collect <rumdl_file)
@test 'format gives rumdl a Markdown file for stdin' "$(path extension "$markdown_file")" = .md
@test 'format removes the temporary Markdown file' ! -e "$markdown_file"
@test 'format preserves spaces in filenames' "$(invoke format 'my file.py')" = 'format|my file.py'
@test 'format accepts an extension override' "$(invoke format --extension py input)" = 'format|input'
@test 'format reads Python from stdin' "$(invoke format --extension .py)" = 'format|--stdin-filename|tmp.py|-'
@test 'format uses Zsh for an extension override' "$(invoke format --extension zsh input)" = '--language-dialect|zsh|--write|input'
@test 'format passes TOML files to Tombi' "$(invoke format config.toml)" = 'format|config.toml'
@test 'format reads TOML from stdin' "$(invoke format --extension toml)" = 'format|-'

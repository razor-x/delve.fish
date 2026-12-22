source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_filter_errors format formatter
@test 'format preserves spaces in filenames' "$(invoke format 'my file.py')" = 'format|my file.py'
@test 'format accepts an extension override' "$(invoke format -e py input)" = 'format|input'
@test 'format reads Python from stdin' "$(invoke format --extension .py)" = 'format|--stdin-filename|tmp.py|-'

source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_filter_errors lint linter
@test 'lint preserves spaces in filenames' "$(invoke lint 'my file.py')" = 'check|my file.py'
@test 'lint accepts a dotted extension override' "$(invoke lint -e .py input)" = 'check|input'
@test 'lint reads Python from stdin' "$(invoke lint --extension py)" = 'check|--stdin-filename|tmp.py|-'

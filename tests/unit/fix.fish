source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_filter_errors fix fixer
@test 'fix requires a filename for Go' "$(invoke fix -e go)" = 'exit 2
stderr: fix: fixing .go files requires a filename'
@test 'fix preserves spaces in filenames' "$(invoke fix 'my file.py')" = 'check|--fix|my file.py'
@test 'fix accepts an extension override' "$(invoke fix --extension py input)" = 'check|--fix|input'
@test 'fix reads Python from stdin' "$(invoke fix -e .py)" = 'check|--fix|--stdin-filename|tmp.py|-'

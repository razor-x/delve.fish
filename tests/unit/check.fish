source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args clang-check
functions --copy print_args pyright
functions --copy print_args mago

test_filter_errors check checker
@test 'check requires a filename for Python' "$(invoke check -e py)" = 'exit 2
stderr: check: checking .py files requires a filename'
@test 'check preserves spaces in filenames' "$(invoke check 'my file.py')" = 'my file.py'
@test 'check accepts a dotted extension override' "$(invoke check --extension .py input)" = input
@test 'check reads C from stdin' "$(invoke check -e .c)" = '/dev/stdin|--|-x|c|-iquote|.'
@test 'check reads PHP from stdin' "$(invoke check -e php)" = 'analyse|--stdin-input|/dev/stdin'

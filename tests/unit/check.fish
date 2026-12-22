source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args clang-check
functions --copy print_args pyright
functions --copy print_args mago

function go
    print_args $argv[1] (path extension $argv[2]) (string collect <$argv[2])
end

test_filter_errors check checker
@test 'check gives Pyright a Python source file for stdin' (string match -q '*.py' (check -e py <input)) $status -eq 0
@test 'check removes the Python source file' (count delve_*.py) -eq 0
@test 'check preserves spaces in filenames' "$(invoke check 'my file.py')" = 'my file.py'
@test 'check accepts a dotted extension override' "$(invoke check --extension .py input)" = input
@test 'check reads C from stdin' "$(invoke check -e .c)" = '/dev/stdin|--|-x|c|-iquote|.'
@test 'check passes Go stdin to go vet' "$(check -e go <input)" = 'vet|.go|sample input'
@test 'check reads PHP from stdin' "$(invoke check -e php)" = 'analyse|--stdin-input|/dev/stdin'

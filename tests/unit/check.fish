source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args bash
functions --copy print_args node
functions --copy print_args luac
functions --copy print_args ruby
functions --copy print_args clang-check
functions --copy print_args fish
functions --copy print_args zsh
functions --copy print_args pyright
functions --copy print_args mago
functions --copy print_args tsc

function go
    print_args "$argv[1]" (path extension "$argv[2]") (string collect <"$argv[2]")
end

test_filter_errors check checker
@test 'check parses Bash files' "$(invoke check --extension bash input)" = '-o|noexec|--|input'
@test 'check uses Bash for sh stdin' "$(invoke check --extension sh)" = '-o|noexec|--'
@test 'check parses JavaScript files' "$(invoke check --extension js input)" = '--check|--|input'
@test 'check parses Lua files' "$(invoke check --extension lua input)" = '-p|--|input'
@test 'check reads Lua from stdin' "$(invoke check --extension lua)" = '-p|--|-'
@test 'check parses Ruby files' "$(invoke check --extension rb input)" = '-c|--|input'
@test 'check gives Pyright a Python source file for stdin' (string match --quiet '*.py' (check --extension py <input)) "$status" -eq 0
@test 'check removes the Python source file' (count delve_*.py) -eq 0
@test 'check uses tsc without emitting JavaScript for stdin' (string match --quiet -- '--noEmit|*.ts' (check --extension ts <input)) "$status" -eq 0
@test 'check keeps JSX enabled for TSX stdin' (string match --quiet -- '--noEmit|--jsx|react-jsx|--skipLibCheck|*.tsx' (check --extension .tsx <input)) "$status" -eq 0
@test 'check rejects unsupported stdin extensions' "$(invoke check --extension unknown)" = 'exit 2
stderr: check: no checker available for .unknown files'
@test 'check preserves spaces in filenames' "$(invoke check 'my file.py')" = 'my file.py'
@test 'check accepts a dotted extension override' "$(invoke check --extension .py input)" = input
@test 'check reads C from stdin' "$(invoke check --extension .c)" = '/dev/stdin|--|--language|c|-iquote|.'
@test 'check parses Fish without running it' "$(invoke check --extension fish input)" = '--no-config|--no-execute|--|input'
@test 'check parses Zsh without running it' "$(invoke check --extension zsh input)" = '--no-rcs|--no-exec|--|input'
@test 'check passes Go stdin to go vet' "$(check --extension go <input)" = 'vet|.go|sample input'
@test 'check reads PHP from stdin' "$(invoke check --extension php)" = 'analyse|--stdin-input|/dev/stdin'

function cat
    return 23
end
@test 'check stops before Pyright if copying stdin fails' (check --extension py <input) "$status" -eq 23
@test 'check removes incomplete stdin files' (count delve_*.py) -eq 0

function mktemp
    return 24
end
@test 'check stops if temporary directory creation fails' (check --extension go <input) "$status" -eq 24

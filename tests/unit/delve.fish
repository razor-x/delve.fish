source (status dirname)/../helpers.fish; or exit 1

set --function help "$(invoke delve --help)"
@test 'delve without arguments shows help' "$(invoke delve)" = "$help"
@test 'delve accepts the short help flag' "$(invoke delve -h)" = "$help"
@test 'delve help includes usage' (string match --quiet 'usage: delve COMMAND*' "$help") "$status" -eq 0
@test 'delve rejects unknown commands' "$(invoke delve unknown)" = "exit 2
stderr: delve: unknown command: unknown
Use 'delve --help' for usage."

for cmd in format lint fix check compile run repl serve
    function "$cmd"
        print_args $argv
    end
    @test "delve dispatches $cmd and preserves arguments" "$(invoke delve "$cmd" 'two words' --flag)" = 'two words|--flag'
end

function run
    read --function line
    echo "$line"
    echo 'script error' >&2
    return 23
end

@test 'delve preserves stdin, stderr and exit status' "$(invoke delve run)" = 'sample input
exit 23
stderr: script error'

source (status dirname)/../../completions/delve.fish

@test 'delve completes subcommands' (complete --do-complete 'delve fo' | string match --quiet 'format*') "$status" -eq 0
@test 'delve completes help' (complete --do-complete 'delve --h' | string match --quiet -- '--help*') "$status" -eq 0
@test 'delve completes subcommand options' (complete --do-complete 'delve format --ext' | string match --quiet -- '--extension*') "$status" -eq 0
@test 'delve completes extension values' (complete --do-complete 'delve format -e p' | string match --quiet 'py*') "$status" -eq 0
@test 'delve completes filenames with spaces' (complete --do-complete 'delve run my' | string match --quiet 'my file.py*') "$status" -eq 0
@test 'delve completes serve options' (complete --do-complete 'delve serve --lis' | string match --quiet -- '--listen*') "$status" -eq 0

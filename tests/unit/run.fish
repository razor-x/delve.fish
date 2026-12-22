source (status dirname)/../helpers.fish; or exit 1

function python
    if test "$argv[1]" = -
        read --function line
        echo "$line"
        return
    end
    print_args $argv
    echo 'script error' >&2
    return 23
end

test_extension_errors run runner
@test 'run forwards stdin to the interpreter' "$(invoke run --extension py)" = 'sample input'
@test 'run forwards arguments, stderr and exit status' "$(invoke run 'my file.py' 'two words' --flag)" = 'my file.py|two words|--flag
exit 23
stderr: script error'
@test 'run overrides the file extension' "$(invoke run --extension .py source.unknown)" = 'source.unknown
exit 23
stderr: script error'

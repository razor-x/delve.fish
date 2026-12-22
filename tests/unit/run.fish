source (status dirname)/../helpers.fish; or exit 1

function python
    if test "$argv[1]" = -
        read --local line
        echo "$line"
        return
    end
    print_args $argv
    echo 'script error' >&2
    return 23
end

test_extension_errors run
expect 0 'sample input' '' run -e py
expect 23 'my file.py|two words|--flag' 'script error' run 'my file.py' 'two words' --flag
expect 23 'source.unknown' 'script error' run --extension .py source.unknown

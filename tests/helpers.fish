set --prepend fish_function_path (path resolve (status dirname)/../functions)
set --local workdir (mktemp -d)
or exit 1

function cleanup --on-event fish_exit --inherit-variable workdir
    rm -rf -- "$workdir"
end

cd "$workdir"; or exit 1
echo 'sample input' >input
touch 'my file.py' source.unknown

function expect --argument-names expected_status expected_stdout stderr_pattern
    set --erase argv[1..3]
    set --local PATH
    $argv <input >stdout 2>stderr
    set --local actual_status $status
    set --local actual_stdout (string collect <stdout)
    set --local actual_stderr (string collect <stderr)

    if test $actual_status -eq $expected_status
        and test "$actual_stdout" = "$expected_stdout"
        and string match --quiet -- "$stderr_pattern" "$actual_stderr"
        return 0
    end

    echo "Failed: "(string join ' ' -- (string escape -- $argv)) >&2
    echo "Expected status $expected_status, stdout '$expected_stdout', stderr matching '$stderr_pattern'" >&2
    echo "Got status $actual_status, stdout '$actual_stdout', stderr '$actual_stderr'" >&2
    exit 1
end

function print_args
    string join '|' -- $argv
    return 0
end

function test_file_errors --argument-names cmd
    expect 1 '' "$cmd: no file exists named missing.py" $cmd missing.py
    expect 1 '' "$cmd: cannot *missing a file extension*" $cmd input
    expect 2 '' "$cmd: no * available for .unknown files" $cmd source.unknown
end

function test_extension_errors --argument-names cmd
    test_file_errors $cmd
    expect 1 '' "usage: COMMAND | $cmd *" $cmd
    expect 2 '' "*$cmd: -e:*" $cmd -e
end

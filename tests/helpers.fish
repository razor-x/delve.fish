set --prepend fish_function_path (path resolve (status dirname)/../functions)
cd "$TMPDIR"; or exit 1
echo 'sample input' >input
touch 'my file.py' source.unknown

function invoke
    set --function PATH
    set --function --export LC_ALL C
    $argv <input 2>stderr
    set --function code "$status"
    if test "$code" -ne 0
        echo "exit $code"
    end
    if test -s stderr
        echo "stderr: $(string collect <stderr)"
    end
end

function print_args
    string join '|' -- $argv
    return 0
end

function test_file_errors --argument-names cmd tool
    @test "$cmd rejects missing files" "$(invoke "$cmd" missing.py)" = "exit 1
stderr: $cmd: no file exists named missing.py"
    @test "$cmd rejects unsupported extensions" "$(invoke "$cmd" source.unknown)" = "exit 2
stderr: $cmd: no $tool available for .unknown files"
end

function test_extension_errors --argument-names cmd tool
    test_file_errors "$cmd" "$tool"
    @test "$cmd rejects files without an extension" "$(invoke "$cmd" input)" = "exit 1
stderr: $cmd: cannot $cmd files missing a file extension: input
use '$cmd --extension EXT FILE' to $cmd this file"
    @test "$cmd requires an extension for stdin" "$(invoke "$cmd")" = "exit 1
stderr: usage: COMMAND | $cmd (-e | --extension) EXT"
    @test "$cmd requires a value for -e" "$(invoke "$cmd" -e)" = "exit 2
stderr: $cmd: -e: option requires an argument"
end

function test_filter_errors --argument-names cmd tool
    test_extension_errors "$cmd" "$tool"
    @test "$cmd rejects multiple files" "$(invoke "$cmd" first second)" = "exit 1
stderr: usage: $cmd [(-e | --extension) EXT] FILE
       COMMAND | $cmd (-e | --extension) EXT"
end

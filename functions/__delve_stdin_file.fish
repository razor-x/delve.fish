function __delve_stdin_file \
    --description 'Create a temporary file for stdin and register cleanup' \
    --argument-names suffix

    argparse directory tmpdir -- $argv[2..]
    or return

    set --function dir
    set --function file
    if set --query --function _flag_directory
        set dir "$(mktemp --directory "$PWD/.delve.XXXXXXXXXX")"
        or return
        set file "$dir/stdin$suffix"
    else if set --query --function _flag_tmpdir
        set file "$(mktemp --suffix "$suffix")"
        or return
    else
        set file "$(mktemp "$PWD/delve_XXXXXXXXXX$suffix")"
        or return
    end

    set --function cleanup __delve_cleanup_(string escape --style=var -- "$file")
    function "$cleanup" --on-event "delve_cleanup:$file" \
        --on-event fish_postexec --on-event fish_exit --on-signal INT \
        --inherit-variable cleanup --inherit-variable file --inherit-variable dir
        functions --erase "$cleanup"
        rm --force -- "$file"
        if set --query dir[1]
            rmdir -- "$dir"
        end
    end

    echo "$file"
end

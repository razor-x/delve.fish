function __delve_stdin_file
    argparse directory -- $argv
    or return

    set --function suffix "$argv[1]"
    set --function dir
    set --function file
    if set --query --function _flag_directory
        set dir "$(mktemp --directory "$PWD/.delve.XXXXXXXXXX")"
        or return
        set file "$dir/stdin$suffix"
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

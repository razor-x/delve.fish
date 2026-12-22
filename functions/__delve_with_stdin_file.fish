function __delve_with_stdin_file --argument-names action extension
    set --function cmd $argv[3..]
    set --function dir
    set --function file
    if contains "$extension" .go .php
        set dir (mktemp --directory "$PWD/.delve.XXXXXXXXXX")
        or return
        set file "$dir/stdin$extension"
    else
        set file (mktemp "$PWD/delve_XXXXXXXXXX$extension")
        or return
    end

    set --function cleanup __delve_cleanup_(string escape --style=var -- "$file")
    function "$cleanup" --on-event fish_postexec --on-event fish_exit --on-signal INT \
        --inherit-variable cleanup --inherit-variable file --inherit-variable dir
        functions --erase "$cleanup"
        rm --force -- "$file"
        if set --query dir[1]
            rmdir -- "$dir"
        end
    end

    cat >"$file"
    set --function result "$status"
    if test "$result" -eq 0
        if test "$action" = check
            $cmd "$file"
            set result "$status"
        else
            $cmd "$file" >&2
            set result "$status"
            if test "$result" -eq 0; or test "$extension" = .go -a "$result" -eq 1
                cat "$file"; or set result "$status"
            end
        end
    end
    functions --query "$cleanup"; and "$cleanup"
    return "$result"
end

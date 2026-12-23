function check \
    --description 'Run a syntax checker, type checker, or static analyzer on a file or stdin'

    argparse 'e/extension=' -- $argv
    or return

    set --function arg_count (count $argv)

    if test "$arg_count" -eq 0
        set --function use_stdin true
    else
        set --function use_stdin false
    end

    if $use_stdin
        set --function read_from_file false
    else
        set --function read_from_file true
    end

    if set --query --function _flag_extension
        if not string match --quiet '.*' "$_flag_extension"
            set --function extension ".$_flag_extension"
        else
            set --function extension "$_flag_extension"
        end
    end

    if test "$arg_count" -gt 1
        echo 'usage: check [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and isatty stdin
        echo 'usage: check [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and not set --query --function extension
        echo 'usage: COMMAND | check (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "check: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "check: cannot check files missing a file extension: $file" >&2
        echo "use 'check -e EXT FILE' to check this file" >&2
        return 1
    end

    set --function tmp_extensions \
        .go \
        .py \
        .ts .tsx

    if $use_stdin; and contains "$extension" $tmp_extensions
        set --function use_tmp_file true
    else
        set --function use_tmp_file false
    end

    set --function tmp_options
    switch "$extension"
        case .bash .sh
            set --function cmd bash -o noexec --
        case .c
            set --function cmd clang-check
            if $use_stdin
                set --append cmd /dev/stdin -- --language c -iquote .
            end
        case .fish
            set --function cmd fish --no-config --no-execute --
        case .go
            set --function cmd go vet
            set --append tmp_options --directory
        case .js
            set --function cmd node --check --
        case .lua
            set --function cmd luac -p --
            if $use_stdin
                set --append cmd -
            end
        case .php
            set --function cmd mago analyse
            if $use_stdin
                set --append cmd --stdin-input /dev/stdin
            end
        case .py
            set --function cmd pyright
        case .rb
            set --function cmd ruby -c --
        case .ts
            set --function cmd tsc --noEmit
        case .tsx
            set --function cmd tsc --noEmit --jsx react-jsx --skipLibCheck
        case .zsh
            set --function cmd zsh --no-rcs --no-exec --
        case '*'
            echo "check: no checker available for $extension files" >&2
            return 2
    end

    if $use_tmp_file
        set --function file "$(__delve_stdin_file "$extension" $tmp_options)"
        or return
        cat >"$file"; and $cmd "$file"
        set --function result "$status"
        emit "delve_cleanup:$file"
        return "$result"
    end

    if $read_from_file
        set --append cmd "$file"
    end
    $cmd
end

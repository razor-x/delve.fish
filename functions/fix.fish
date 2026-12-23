function fix \
    --description 'Fix linter issues in a file or stdin with an appropriate code linter'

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
        echo 'usage: fix [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and isatty stdin
        echo 'usage: fix [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and not set --query --function extension
        echo 'usage: COMMAND | fix (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "fix: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "fix: cannot fix files missing a file extension: $file" >&2
        echo "use 'fix -e EXT FILE' to fix this file" >&2
        return 1
    end

    set --function tmp_extensions \
        .go \
        .php

    if $use_stdin; and contains "$extension" $tmp_extensions
        set --function use_tmp_file true
    else
        set --function use_tmp_file false
    end

    # TODO: if $read_from_file but not $write_to_file don't --write

    set --function tmp_options
    switch "$extension"
        case .go
            set --function cmd golangci-lint run --fix
            set --append tmp_options --directory
            set --function print_statuses 0 1
        case .js .jsx .ts .tsx .css
            set --function cmd biome lint --write
            if $use_stdin
                set --append cmd --stdin-file-path "tmp.$extension"
            end
        case .md
            set --function cmd rumdl check --fix --
            if $use_stdin
                set --append cmd -
            end
        case .php
            set --function cmd mago lint --fix
            set --append tmp_options --directory
            set --function print_statuses 0
        case .py
            set --function cmd ruff check --fix
            if $use_stdin
                set --append cmd --stdin-filename tmp.py -
            end
        case .rb
            set --function cmd rubocop --enable-pending-cops --lint --autocorrect
            if $use_stdin
                set --append cmd --stderr --stdin tmp.rb
            end
        case '*'
            echo "fix: no fixer available for $extension files" >&2
            return 2
    end

    if $use_tmp_file
        set --function file "$(__delve_stdin_file "$extension" $tmp_options)"
        or return
        cat >"$file"
        set --function result "$status"
        if test "$result" -eq 0
            $cmd "$file" >&2
            set result "$status"
            if contains "$result" $print_statuses
                cat "$file"; or set result "$status"
            end
        end
        emit "delve_cleanup:$file"
        return "$result"
    end

    if $read_from_file
        set --append cmd "$file"
    end
    $cmd
end

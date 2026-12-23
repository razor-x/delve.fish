function lint \
    --description 'Lint a file or stdin with an appropriate code linter'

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
        echo 'usage: lint [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and isatty stdin
        echo 'usage: lint [(-e | --extension) EXT] FILE' >&2
        echo '       COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if $use_stdin; and not set --query --function extension
        echo 'usage: COMMAND | lint (-e | --extension) EXT' >&2
        return 1
    end

    if test "$arg_count" -eq 1
        set --function file "$argv[1]"

        if not test -f "$file"
            echo "lint: no file exists named $file" >&2
            return 1
        end

        if not set --query --function extension
            set --function extension (path extension "$file")
        end
    end

    if test -z "$extension"
        echo "lint: cannot lint files missing a file extension: $file" >&2
        echo "use 'lint -e EXT FILE' to lint this file" >&2
        return 1
    end

    # UPSTREAM: Lint a file because Biome returns source instead of diagnostics on stdin.
    # https://github.com/biomejs/biome/issues/10077
    set --function biome_extensions .js .jsx .ts .tsx .json .jsonc .css .graphql

    # ShellCheck uses the .bash suffix to infer Bash when there is no shebang.
    set --function tmp_extensions \
        .bash \
        .go \
        $biome_extensions

    if $use_stdin; and contains "$extension" $tmp_extensions
        set --function use_tmp_file true
    else
        set --function use_tmp_file false
    end

    set --function tmp_options
    switch "$extension"
        case .bash .sh
            set --function cmd shellcheck
            set --append tmp_options --tmpdir
            if $use_stdin; and not $use_tmp_file
                set --append cmd -
            end
        case .clj
            set --function cmd clj-kondo --lint
            if $use_stdin
                set --append cmd -
            end
        case .go
            set --function cmd golangci-lint run
            set --append tmp_options --tmpdir
        case $biome_extensions
            set --function cmd biome lint
        case .toml
            set --function cmd tombi lint
            if $use_stdin
                set --append cmd -
            end
        case .lua
            set --function cmd selene
            if $use_stdin
                set --append cmd -
            end
        case .md
            set --function cmd rumdl check --
            if $use_stdin
                set --append cmd -
            end
        case .php
            set --function cmd mago lint
            if $use_stdin
                set --append cmd --stdin-input /dev/stdin
            end
        case .py
            set --function cmd ruff check
            if $use_stdin
                set --append cmd --stdin-filename tmp.py -
            end
        case .rb
            set --function cmd rubocop --enable-pending-cops --lint
            if $use_stdin
                set --append cmd --stdin tmp.rb
            end
        case '*'
            echo "lint: no linter available for $extension files" >&2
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

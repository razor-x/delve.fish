function delve --description 'Pick a development tool by file extension'
    if not set --query argv[1]
        set argv --help
    end

    switch "$argv[1]"
        case -h --help
            printf '%s\n' \
                'usage: delve COMMAND [ARGS...]' \
                '       delve [-h | --help]' \
                '' \
                'Commands:' \
                '  format   Format a file or stdin' \
                '  lint     Report lint issues' \
                '  fix      Apply automatic lint fixes' \
                '  check    Check syntax or types' \
                '  compile  Build an executable or browser bundle' \
                '  run      Run a file or stdin' \
                '  repl     Start an interactive session' \
                '  serve    Serve the current directory over HTTP' \
                '' \
                'Use -e or --extension EXT with format, lint, fix, check, or run' \
                'to override the file extension or read from stdin.'
        case format lint fix check compile run repl serve
            $argv[1] $argv[2..-1]
        case '*'
            printf 'delve: unknown command: %s\n' "$argv[1]" >&2
            printf "Use 'delve --help' for usage.\n" >&2
            return 2
    end
end

function __fish_complete_check_files
    set --function token \
        (string replace --regex '\.$' '' -- (commandline --cut-at-cursor --current-token))

    for file in \
        "$token"*.bash \
        "$token"*.c \
        "$token"*.fish \
        "$token"*.go \
        "$token"*.js \
        "$token"*.lua \
        "$token"*.ts \
        "$token"*.tsx \
        "$token"*.php \
        "$token"*.py \
        "$token"*.rb \
        "$token"*.sh \
        "$token"*.zsh \
        "$token"*/
        if test -e "$file"
            echo "$file"
        end
    end
end

function __fish_complete_check_extensions
    printf '%s\t%s\n' \
        bash Bash \
        c C \
        fish Fish \
        go Go \
        js JavaScript \
        lua Lua \
        ts TypeScript \
        tsx 'TypeScript JSX' \
        php PHP \
        py Python \
        rb Ruby \
        sh Shell \
        zsh Zsh
end

complete \
    --command check \
    --short-option e \
    --long-option extension \
    --exclusive \
    --arguments '(__fish_complete_check_extensions)' \
    --description 'Set the extension for stdin or override the file extension'

complete \
    --command check \
    --no-files \
    --condition 'not __fish_seen_argument --short e --long extension' \
    --arguments '(__fish_complete_check_files)'

complete \
    --command check \
    --condition '__fish_seen_argument --short e --long extension'

function __fish_complete_lint_files
    set --function token \
        (string replace --regex '\.$' '' -- (commandline --cut-at-cursor --current-token))

    for file in \
        "$token"*.bash \
        "$token"*.sh \
        "$token"*.clj \
        "$token"*.go \
        "$token"*.js \
        "$token"*.jsx \
        "$token"*.ts \
        "$token"*.tsx \
        "$token"*.json \
        "$token"*.jsonc \
        "$token"*.css \
        "$token"*.graphql \
        "$token"*.toml \
        "$token"*.lua \
        "$token"*.md \
        "$token"*.php \
        "$token"*.py \
        "$token"*.rb \
        "$token"*/
        if test -e "$file"
            echo "$file"
        end
    end
end

function __fish_complete_lint_extensions
    printf '%s\t%s\n' \
        bash Bash \
        sh Shell \
        clj Clojure \
        go Go \
        js JavaScript \
        jsx 'JavaScript JSX' \
        ts TypeScript \
        tsx 'TypeScript JSX' \
        json JSON \
        jsonc 'JSON with Comments' \
        css CSS \
        graphql GraphQL \
        toml TOML \
        lua Lua \
        md Markdown \
        php PHP \
        py Python \
        rb Ruby
end

complete \
    --command lint \
    --short-option e \
    --long-option extension \
    --exclusive \
    --arguments '(__fish_complete_lint_extensions)' \
    --description 'Explicitly set file extension'

complete \
    --command lint \
    --no-files \
    --condition 'not __fish_seen_argument --short e --long extension' \
    --arguments '(__fish_complete_lint_files)'

complete \
    --command lint \
    --condition '__fish_seen_argument --short e --long extension'

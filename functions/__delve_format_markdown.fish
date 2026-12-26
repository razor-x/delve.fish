function __delve_format_markdown \
    --description 'Format Markdown and its fenced code blocks' \
    --argument-names file

    set --function fence_extensions \
        bash \
        sh \
        zsh \
        c \
        clj \
        fish \
        go \
        js \
        jsx \
        ts \
        tsx \
        json \
        jsonc \
        html \
        css \
        graphql \
        yaml \
        yml \
        toml \
        lua \
        php \
        py \
        rb

    set --function language_aliases \
        'shell="sh"' \
        'clojure="clj"' \
        'javascript="js"' \
        'typescript="ts"' \
        'python="py"' \
        'ruby="rb"'

    set --function config \
        enabled=true \
        'normalize-language="exact"' \
        "language-aliases={$(string join , $language_aliases)}"

    for ext in $fence_extensions
        set --local tool "delve-$ext"
        set --local format "delve format --extension $ext"
        set --append config \
            "languages.$ext.format=['$tool']" \
            "tools.$tool.command=['fish','--no-config','--command','$format']"
    end

    set --function --export fish_function_path (status dirname)
    set --function cmd rumdl fmt --silent \
        --config "code-block-tools={$(string join , $config)}" --

    if set --query argv[1]
        $cmd "$file"
        return
    end

    set file "$(__delve_stdin_file .md)"
    or return
    cat >"$file"; and $cmd "$file"; and cat "$file"
    set --function result "$status"
    emit "delve_cleanup:$file"
    return "$result"
end

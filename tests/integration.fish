set --prepend fish_function_path (path resolve functions)

function test_rewrite --argument-names cmd fixture expected ext
    set --query argv[4]; or set ext (path extension "$fixture")
    set --function file "$TMPDIR/input$ext"
    cp "$fixture" "$file"; or exit 1

    pushd "$TMPDIR"; or exit 1
    set --function output "$("$cmd" --extension "$ext" <"$file")"
    @test "$cmd accepts $ext on stdin" "$status" -eq 0
    @test "$cmd writes rewritten $ext to stdout" "$output" = "$expected"
    popd
    @test "$cmd leaves the $ext input unchanged in stdin mode" (cmp --silent "$fixture" "$file") "$status" -eq 0

    "$cmd" "$file" >/dev/null
    @test "$cmd accepts a $ext file" "$status" -eq 0
    @test "$cmd rewrites $ext in place" "$(string collect <"$file")" = "$expected"
end

function test_lint --argument-names fixture diagnostic code ext
    set --query argv[4]; or set ext (path extension "$fixture")
    set --function file "$TMPDIR/input$ext"
    cp "$fixture" "$file"; or exit 1

    set --function output (lint "$file" 2>&1)
    @test "lint returns $code for $ext files with $diagnostic" "$status" -eq "$code"
    @test "lint reports $diagnostic for $ext files" (string match --quiet "*$diagnostic*" $output) "$status" -eq 0
    @test "lint leaves the $ext file unchanged" (cmp --silent "$fixture" "$file") "$status" -eq 0

    # TODO: Re-enable the skipped assertions when Biome reports lint diagnostics on stdin.
    if contains "$ext" .js .jsx .ts .tsx
        @echo "SKIP Biome exit status and diagnostics for $ext stdin"
        return
    end

    set output (lint --extension "$ext" <"$file" 2>&1)
    @test "lint returns $code for $ext stdin with $diagnostic" "$status" -eq "$code"
    if contains "$ext" .json .jsonc .css .graphql
        @echo "SKIP Biome diagnostics for $ext stdin"
        return
    end
    @test "lint reports $diagnostic for $ext stdin" (string match --quiet "*$diagnostic*" $output) "$status" -eq 0
end

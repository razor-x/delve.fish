source (status dirname)/../integration.fish; or exit 1

function test_binary --argument-names fixture
    set --function ext (path extension "$fixture")
    set --function file "$TMPDIR/main$ext"
    cp "$fixture" "$file"; or exit 1
    compile "$file"
    @test "compile builds a $ext file" "$status" -eq 0
    @test "compile produces an executable for $ext" -x "$TMPDIR/main"
    @test "the compiled $ext program runs" "$("$TMPDIR/main")" = 'Hello, World!'
    rm "$TMPDIR/main"; or exit 1
end

test_binary devel-world/c/main.c
test_binary devel-world/go/main.go

for fixture in devel-world/{javascript,typescript}/{,react/}index.*
    set --local ext (path extension "$fixture")
    set --local file "$TMPDIR/index$ext"
    cp "$fixture" "$file"; or exit 1
    compile "$file" >/dev/null
    @test "compile builds $ext for the browser" "$status" -eq 0
    @test "compile bundles the $ext program" (string match --quiet '*Hello, World!*' <"$TMPDIR/index.dist.js") "$status" -eq 0
    @test "compile links the $ext bundle from HTML" (string match --quiet '*src="index.dist.js"*' <"$TMPDIR/index.html") "$status" -eq 0
    if contains "$ext" .jsx .tsx
        @test "compile includes a React import map for $ext" (string match --quiet '*"react-dom/client":*' <"$TMPDIR/index.html") "$status" -eq 0
    end
    rm "$TMPDIR/index.dist.js" "$TMPDIR/index.html"; or exit 1
end

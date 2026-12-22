source (status dirname)/../integration.fish; or exit 1

for fixture in devel-world/{javascript,typescript}/{,react/}index.*
    set --local ext (path extension $fixture)
    set --local file "$TMPDIR/index$ext"
    cp "$fixture" "$file"; or exit 1
    compile "$file" >/dev/null
    @test "compile builds $ext for the browser" $status -eq 0
    @test "compile bundles the $ext program" (string match -q '*Hello, World!*' <"$TMPDIR/index.dist.js") $status -eq 0
    @test "compile links the $ext bundle from HTML" (string match -q '*src="index.dist.js"*' <"$TMPDIR/index.html") $status -eq 0
    if contains $ext .jsx .tsx
        @test "compile includes a React import map for $ext" (string match -q '*"react-dom/client":*' <"$TMPDIR/index.html") $status -eq 0
    end
    rm "$TMPDIR/index.dist.js" "$TMPDIR/index.html"; or exit 1
end

source (status dirname)/../integration.fish; or exit 1

function test_run --argument-names fixture ext
    set --query argv[2]; or set ext (path extension "$fixture")
    set --function file "$TMPDIR/main$ext"
    cp "$fixture" "$file"; or exit 1

    set --function output "$(run "$file")"
    @test "run executes a $ext file" "$status" -eq 0
    @test "run prints the $ext program's output" "$output" = 'Hello, World!'
    set output "$(run --extension "$ext" <"$file")"
    @test "run executes $ext from stdin" "$status" -eq 0
    @test "run prints the piped $ext program's output" "$output" = 'Hello, World!'
end

test_run devel-world/c/main.c
test_run devel-world/fish/main.fish
test_run devel-world/go/main.go
test_run devel-world/javascript/main.js
test_run devel-world/javascript/main.js .jsx
test_run devel-world/typescript/main.ts
test_run devel-world/typescript/main.ts .tsx
test_run devel-world/lua/main.lua
test_run devel-world/php/main.php
test_run devel-world/python/main.py
test_run devel-world/ruby/main.rb
test_run devel-world/shell/main.sh
test_run devel-world/shell/main.sh .bash
test_run devel-world/shell/main.zsh

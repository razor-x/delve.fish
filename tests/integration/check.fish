source (status dirname)/../integration.fish; or exit 1

function test_check --argument-names fixture diagnostic code
    set --function ext (path extension "$fixture")
    set --function output (check "$fixture" 2>&1)
    @test "check rejects $ext files with $diagnostic" "$status" -eq "$code"
    @test "check reports $diagnostic for $ext files" (string match --quiet "*$diagnostic*" $output) "$status" -eq 0

    set fixture (path resolve "$fixture")
    pushd "$TMPDIR"; or exit 1
    set output (cat "$fixture" | check --extension "$ext" 2>&1)
    @test "check rejects $ext stdin with $diagnostic" "$status" -eq "$code"
    @test "check reports $diagnostic for $ext stdin" (string match --quiet "*$diagnostic*" $output) "$status" -eq 0
    popd
end

begin
    set --local --export C_INCLUDE_PATH (clang --print-resource-dir)/include
    test_check devel-world/c/unchecked.c 'incompatible pointer to integer conversion' 1
    @test 'check accepts valid C' (check devel-world/c/main.c 2>/dev/null) "$status" -eq 0
    pushd "$TMPDIR"; or exit 1
    echo 'int value;' >local.h
    @test 'check finds quoted C headers in the current directory' (echo '#include "local.h"' | check --extension c) "$status" -eq 0
    popd
end

test_check devel-world/fish/unchecked.fish 'Missing end' 127
test_check devel-world/shell/unchecked.zsh 'parse error' 1
for ext in bash sh js lua rb
    set --local fixture "$TMPDIR/unchecked.$ext"
    echo '(' >"$fixture"
    @test "check rejects invalid $ext files" (check "$fixture" &>/dev/null) "$status" -ne 0
    @test "check rejects invalid $ext stdin" (check --extension "$ext" <"$fixture" &>/dev/null) "$status" -ne 0
end
@test 'check parses JavaScript without running it' (echo 'process.exit(23)' | check --extension js) "$status" -eq 0
@test 'check parses Lua without running it' (echo 'os.exit(23)' | check --extension lua) "$status" -eq 0
for ext in bash fish rb sh zsh
    @test "check parses $ext stdin without running it" (echo 'exit 23' | check --extension "$ext" >/dev/null) "$status" -eq 0
end
@test 'check accepts valid Fish syntax' (check devel-world/fish/main.fish) "$status" -eq 0
@test 'check accepts Zsh parameter expansion in files' (check devel-world/shell/unformatted.zsh) "$status" -eq 0
@test 'check accepts Zsh parameter expansion on stdin' (check --extension zsh <devel-world/shell/unformatted.zsh) "$status" -eq 0
@test 'check accepts valid Zsh syntax with an undefined variable' (check devel-world/shell/unlinted.zsh) "$status" -eq 0

test_check devel-world/go/unchecked.go 'cannot use "not an int"' 1
mkdir --parents "$TMPDIR/demo/internal/value"; or exit 1
pushd "$TMPDIR/demo"; or exit 1
echo 'module example.org/demo' >go.mod
echo 'package value; const N = 42' >internal/value/value.go
set --local go_source 'package main; import "example.org/demo/internal/value"; var N = value.N'
@test 'check resolves internal Go imports in the current module' (echo "$go_source" | check --extension go) "$status" -eq 0
@test 'check removes its temporary Go directory' (count .delve.*) -eq 0
popd

test_check devel-world/python/unchecked.py reportAssignmentType 1
pushd "$TMPDIR"; or exit 1
echo 'n = 42' >local.py
echo '{"reportUnusedImport": "error"}' >pyrightconfig.json
set --local output (echo 'from .local import n; value: int = n' | check --extension py)
@test 'check resolves relative Python imports' "$status" -eq 0
set output (echo 'import os' | check --extension py)
@test 'check uses the local Pyright configuration' (string match --quiet '*reportUnusedImport*' $output) "$status" -eq 0
@test 'check removes Python input after a type error' (count delve_*.py) -eq 0
popd

test_check devel-world/typescript/unchecked.ts TS2322 2
test_check devel-world/typescript/react/unchecked.tsx TS2741 2
pushd "$TMPDIR"; or exit 1
echo 'export const n = 42' >local.ts
for ext in ts tsx
    @test "check resolves relative imports for $ext stdin" (echo 'import { n } from "./local"; const value: number = n' | check --extension "$ext") "$status" -eq 0
end
@test 'check leaves no temporary TypeScript or emitted files' (count delve_*) -eq 0
popd

test_check devel-world/php/unchecked.php null-operand 1

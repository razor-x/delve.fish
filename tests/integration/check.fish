source (status dirname)/../integration.fish; or exit 1

function test_check --argument-names fixture diagnostic code
    set --local ext (path extension $fixture)
    set --local output (check "$fixture" 2>&1)
    @test "check rejects $ext files with $diagnostic" $status -eq $code
    @test "check reports $diagnostic for $ext files" (string match --quiet "*$diagnostic*" $output) $status -eq 0
end

function test_check_stdin --argument-names fixture diagnostic code
    set --local ext (path extension $fixture)
    set fixture (path resolve "$fixture")
    pushd "$TMPDIR"; or exit 1
    set --local output (cat "$fixture" | check -e $ext 2>&1)
    @test "check rejects $ext stdin with $diagnostic" $status -eq $code
    @test "check reports $diagnostic for $ext stdin" (string match --quiet "*$diagnostic*" $output) $status -eq 0
    popd
end

begin
    set --local --export C_INCLUDE_PATH (clang -print-resource-dir)/include
    test_check devel-world/c/unchecked.c 'incompatible pointer to integer conversion' 1
    @test 'check accepts valid C' (check devel-world/c/main.c 2>/dev/null) $status -eq 0
    test_check_stdin devel-world/c/unchecked.c 'incompatible pointer to integer conversion' 1
    pushd "$TMPDIR"; or exit 1
    echo 'int value;' >local.h
    @test 'check finds quoted C headers in the current directory' (echo '#include "local.h"' | check -e c) $status -eq 0
    popd
end

test_check devel-world/go/unchecked.go 'cannot use "not an int"' 1
test_check_stdin devel-world/go/unchecked.go 'cannot use "not an int"' 1
mkdir -p "$TMPDIR/demo/internal/value"; or exit 1
pushd "$TMPDIR/demo"; or exit 1
echo 'module example.org/demo' >go.mod
echo 'package value; const N = 42' >internal/value/value.go
set --local go_source 'package main; import "example.org/demo/internal/value"; var N = value.N'
@test 'check resolves internal Go imports in the current module' (echo "$go_source" | check -e go) $status -eq 0
@test 'check removes its temporary Go directory' (count .delve.*) -eq 0
popd

test_check devel-world/python/unchecked.py reportAssignmentType 1
test_check_stdin devel-world/python/unchecked.py reportAssignmentType 1
pushd "$TMPDIR"; or exit 1
echo 'n = 42' >local.py
echo '{"reportUnusedImport": "error"}' >pyrightconfig.json
set --local output (echo 'from .local import n; value: int = n' | check -e py)
@test 'check resolves relative Python imports' $status -eq 0
set output (echo 'import os' | check -e py)
@test 'check uses the local Pyright configuration' (string match -q '*reportUnusedImport*' $output) $status -eq 0
@test 'check removes Python input after a type error' (count delve_*.py) -eq 0
popd

test_check devel-world/typescript/unchecked.ts TS2322 2
test_check devel-world/typescript/react/unchecked.tsx TS2741 2

test_check devel-world/php/unchecked.php null-operand 1
set --local output (check -e php <devel-world/php/unchecked.php 2>&1)
@test 'check rejects invalid PHP on stdin' $status -eq 1
@test 'check reports a null operand on stdin' (string match -q '*null-operand*' $output) $status -eq 0

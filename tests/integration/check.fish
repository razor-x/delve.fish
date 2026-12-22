source (status dirname)/../integration.fish; or exit 1

function test_check --argument-names fixture diagnostic code
    set --local ext (path extension $fixture)
    set --local output (check "$fixture" 2>&1)
    @test "check rejects $ext files with $diagnostic" $status -eq $code
    @test "check reports $diagnostic for $ext files" (string match --quiet "*$diagnostic*" $output) $status -eq 0
end

begin
    set --local --export C_INCLUDE_PATH (clang -print-resource-dir)/include
    test_check devel-world/c/unchecked.c 'incompatible pointer to integer conversion' 1
    @test 'check accepts valid C' (check devel-world/c/main.c 2>/dev/null) $status -eq 0
end

test_check devel-world/go/unchecked.go 'cannot use "not an int"' 1
test_check devel-world/python/unchecked.py reportAssignmentType 1
test_check devel-world/typescript/unchecked.ts TS2322 2
test_check devel-world/typescript/react/unchecked.tsx TS2741 2

test_check devel-world/php/unchecked.php null-operand 1
set --local output (check -e php <devel-world/php/unchecked.php 2>&1)
@test 'check rejects invalid PHP on stdin' $status -eq 1
@test 'check reports a null operand on stdin' (string match -q '*null-operand*' $output) $status -eq 0

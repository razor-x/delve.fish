source (status dirname)/../integration.fish; or exit 1

for fixture in devel-world/{javascript,typescript}/{,react/}unlinted.*
    test_rewrite fix "$fixture" "$(string replace '!!x' x <"$fixture")"
end

test_rewrite fix devel-world/markdown/unlinted.md '# Greeting

Hello, World!'

test_rewrite fix devel-world/python/unlinted.py "$(tail --lines=+2 devel-world/python/unlinted.py)"

test_rewrite fix devel-world/ruby/unlinted.rb 'def hello_world
  puts "Hello, World!"
end'

set --local go "$TMPDIR/unlinted.go"
cp devel-world/go/unlinted.go "$go"; or exit 1
set --local issues (fix "$go" 2>&1)
@test 'fix returns the Go lint status' "$status" -eq 1
@test 'fix reports the redundant Go formatting call' (string match --quiet '*S1038*' $issues) "$status" -eq 0
@test 'fix removes the redundant Go formatting call' (cmp --silent devel-world/go/main.go "$go") "$status" -eq 0

set --local fixtures (path resolve devel-world/go)
pushd "$TMPDIR"; or exit 1
fix --extension go <"$fixtures/unlinted.go" >output 2>diagnostics
@test 'fix preserves the Go lint status for stdin' "$status" -eq 1
@test 'fix prints only corrected Go code' (cmp --silent "$fixtures/main.go" output) "$status" -eq 0
@test 'fix reports S1038 on stderr' (string match --quiet '*S1038*' <diagnostics) "$status" -eq 0
fix --extension go <"$fixtures/main.go" >output
@test 'fix accepts clean Go stdin' "$status" -eq 0
@test 'fix preserves clean Go code' (cmp --silent "$fixtures/main.go" output) "$status" -eq 0
echo 'linters: [' >.golangci.yml
fix --extension go <"$fixtures/main.go" >output 2>diagnostics
@test 'fix returns the Go configuration error status' "$status" -eq 3
@test 'fix reports the invalid Go configuration' (string match --quiet '*load config*' <diagnostics) "$status" -eq 0
@test 'fix prints no source on Go configuration errors' ! -s output
@test 'fix removes temporary Go files' (count .delve.*) -eq 0
popd

set --local php "$TMPDIR/unlinted.php"
cp devel-world/php/unlinted.php "$php"; or exit 1
fix "$php" >/dev/null
@test 'fix accepts a PHP file' "$status" -eq 0
@test 'fix removes the constant PHP condition' (string match --quiet '*if (true)*' <"$php") "$status" -eq 1
@test 'fix keeps the PHP statement' (string match --quiet '*Hello, World!*' <"$php") "$status" -eq 0

set fixtures (path resolve devel-world/php)
pushd "$TMPDIR"; or exit 1
fix --extension php <"$fixtures/unlinted.php" >output
@test 'fix accepts PHP on stdin' "$status" -eq 0
@test 'fix prints the same PHP it writes in place' (cmp --silent "$php" output) "$status" -eq 0
fix --extension php <"$fixtures/main.php" >output
@test 'fix accepts clean PHP stdin' "$status" -eq 0
@test 'fix prints PHP even when Mago makes no edits' (cmp --silent "$fixtures/main.php" output) "$status" -eq 0
echo 'invalid = ]' >mago.toml
fix --extension php <"$fixtures/main.php" >output 2>diagnostics
@test 'fix returns the Mago configuration error status' "$status" -eq 2
@test 'fix reports the invalid Mago configuration' (string match --quiet '*mago.toml*' <diagnostics) "$status" -eq 0
@test 'fix prints no source on Mago configuration errors' ! -s output
@test 'fix removes temporary PHP files' (count .delve.*) -eq 0
popd

set --local css "$TMPDIR/unlinted.css"
cp devel-world/css/unlinted.css "$css"; or exit 1
set --local diagnostics (fix "$css" 2>&1)
@test 'fix reports an unfixable CSS error' "$status" -eq 1
@test 'fix identifies the unknown CSS property' (string match --quiet '*noUnknownProperty*' $diagnostics) "$status" -eq 0
@test 'fix preserves unfixable CSS' (cmp --silent devel-world/css/unlinted.css "$css") "$status" -eq 0
set --local output "$(fix --extension css <"$css")"
@test 'fix accepts CSS on stdin' "$status" -eq 0
@test 'fix passes through unfixable CSS on stdin' "$output" = "$(string collect <"$css")"

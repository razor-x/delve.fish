source (status dirname)/../integration.fish; or exit 1

for fixture in devel-world/{javascript,typescript}/{,react/}unlinted.*
    test_rewrite fix $fixture "$(string replace '!!x' x <$fixture)"
end

test_rewrite fix devel-world/python/unlinted.py "$(tail -n +2 devel-world/python/unlinted.py)"

test_rewrite fix devel-world/ruby/unlinted.rb 'def hello_world
  puts "Hello, World!"
end'

set --local go "$TMPDIR/unlinted.go"
cp devel-world/go/unlinted.go "$go"; or exit 1
set --local issues (fix "$go" 2>&1)
@test 'fix returns the Go lint status' $status -eq 1
@test 'fix reports the redundant Go formatting call' (string match -q '*S1038*' $issues) $status -eq 0
@test 'fix removes the redundant Go formatting call' (cmp -s devel-world/go/main.go "$go") $status -eq 0

set --local php "$TMPDIR/unlinted.php"
cp devel-world/php/unlinted.php "$php"; or exit 1
fix "$php" >/dev/null
@test 'fix accepts a PHP file' $status -eq 0
@test 'fix removes the constant PHP condition' (string match -q '*if (true)*' <"$php") $status -eq 1
@test 'fix keeps the PHP statement' (string match -q '*Hello, World!*' <"$php") $status -eq 0

set --local css "$TMPDIR/unlinted.css"
cp devel-world/css/unlinted.css "$css"; or exit 1
set --local diagnostics (fix "$css" 2>&1)
@test 'fix reports an unfixable CSS error' $status -eq 1
@test 'fix identifies the unknown CSS property' (string match -q '*noUnknownProperty*' $diagnostics) $status -eq 0
@test 'fix preserves unfixable CSS' (cmp -s devel-world/css/unlinted.css "$css") $status -eq 0
set --local output "$(fix -e css <"$css")"
@test 'fix accepts CSS on stdin' $status -eq 0
@test 'fix passes through unfixable CSS on stdin' "$output" = "$(string collect <"$css")"

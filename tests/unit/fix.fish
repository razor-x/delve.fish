source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

function golangci-lint
    print_args $argv[1..2] (path extension "$argv[3]")
    echo fixed >"$argv[3]"
    return 1
end

function mago
    print_args $argv[1..2] (path extension "$argv[3]")
    return 1
end

test_filter_errors fix fixer
@test 'fix rejects unsupported stdin extensions' "$(invoke fix --extension unknown)" = 'exit 2
stderr: fix: no fixer available for .unknown files'
set --local php (fix --extension .php <input 2>stderr)
@test 'fix returns the Mago failure status' "$status" -eq 1
@test 'fix prints no PHP on failure' (count $php) -eq 0
@test 'fix routes Mago diagnostics to stderr' "$(string collect <stderr)" = 'lint|--fix|.php'
set --local output (fix --extension go <input 2>stderr)
@test 'fix preserves the Go issue status' "$status" -eq 1
@test 'fix writes only the corrected Go source to stdout' "$output" = fixed
@test 'fix routes Go diagnostics to stderr' "$(string collect <stderr)" = 'run|--fix|.go'
@test 'fix preserves spaces in filenames' "$(invoke fix 'my file.py')" = 'check|--fix|my file.py'
@test 'fix accepts an extension override' "$(invoke fix --extension py input)" = 'check|--fix|input'
@test 'fix reads Python from stdin' "$(invoke fix --extension .py)" = 'check|--fix|--stdin-filename|tmp.py|-'

function cat
    echo incomplete
    return 1
end
fix --extension go <input >stdout 2>stderr
@test 'fix returns the stdin copy failure' "$status" -eq 1
@test 'fix skips golangci-lint when copying stdin fails' ! -s stderr
@test 'fix prints no incomplete Go source' ! -s stdout
@test 'fix removes the incomplete Go input' (count .delve.*) -eq 0

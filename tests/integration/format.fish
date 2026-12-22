set --prepend fish_function_path (path resolve functions)

set --local fixture devel-world/toml/unformatted.toml
set --local file "$TMPDIR/unformatted.toml"
cp "$fixture" "$file"; or exit 1

set --local formatted (format -e toml <"$file")
@test 'format accepts TOML on stdin' $status -eq 0
@test 'format writes formatted TOML to stdout' "$formatted" = 'hello = "World"'
@test 'format leaves the TOML input unchanged in stdin mode' (cmp -s "$fixture" "$file") $status -eq 0

@test 'format accepts a TOML file' (format "$file") $status -eq 0
@test 'format rewrites TOML in place' "$(string collect <"$file")" = 'hello = "World"'

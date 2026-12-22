set --prepend fish_function_path (path resolve functions)

set --local fixture devel-world/toml/unlinted.toml
set --local file "$TMPDIR/unlinted.toml"
cp "$fixture" "$file"; or exit 1

set --local diagnostics (lint "$file" 2>&1)
@test 'lint rejects a TOML file with a duplicate key' $status -eq 1
@test 'lint identifies the duplicate TOML key in the file' (string match --quiet '*duplicate key: hello*' $diagnostics) $status -eq 0
@test 'lint leaves the TOML file unchanged' (cmp -s "$fixture" "$file") $status -eq 0

set diagnostics (lint -e toml <"$file" 2>&1)
@test 'lint rejects duplicate TOML keys on stdin' $status -eq 1
@test 'lint identifies the duplicate TOML key on stdin' (string match --quiet '*duplicate key: hello*' $diagnostics) $status -eq 0

@test 'lint accepts valid TOML files' (lint devel-world/toml/unformatted.toml) $status -eq 0
@test 'lint accepts valid TOML on stdin' (lint -e toml <devel-world/toml/unformatted.toml) $status -eq 0

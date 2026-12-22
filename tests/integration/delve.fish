source (status dirname)/../integration.fish; or exit 1

set --function bin (path resolve bin/delve)
set --function file "$TMPDIR/my script.fish"
printf '%s\n' 'printf "%s\\n" "$argv[1]"' 'echo "script error" >&2' 'exit 23' >"$file"

set --function output "$("$bin" run "$file" 'two words' 2>"$TMPDIR/stderr")"
@test 'delve executable preserves the program exit status' "$status" -eq 23
@test 'delve executable preserves file and argument spaces' "$output" = 'two words'
@test 'delve executable preserves stderr' "$(string collect <"$TMPDIR/stderr")" = 'script error'

set output "$("$bin" run --extension fish <devel-world/fish/main.fish)"
@test 'delve executable accepts stdin' "$status" -eq 0
@test 'delve executable prints stdin program output' "$output" = 'Hello, World!'

mkdir "$TMPDIR/bin"
ln --symbolic "$bin" "$TMPDIR/bin/delve"
set --function --export PATH "$TMPDIR/bin" $PATH
pushd "$TMPDIR"; or exit 1
set output "$(command delve)"
@test 'delve runs through a PATH symlink outside the checkout' "$status" -eq 0
@test 'delve executable defaults to help' (string match --quiet 'usage: delve COMMAND*' "$output") "$status" -eq 0
@test 'delve executable help matches default output' "$(command delve --help)" = "$output"
popd

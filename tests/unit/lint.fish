source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff
functions --copy print_args tombi
touch config.toml

function biome
    print_args "$argv[1]" (path extension "$argv[2]") (string collect <"$argv[2]")
end

test_filter_errors lint linter
@test 'lint passes piped TSX to Biome as a file' "$(lint --extension tsx <input)" = 'lint|.tsx|sample input'
@test 'lint removes the TSX file on success' (count *.tsx) -eq 0
@test 'lint preserves spaces in filenames' "$(invoke lint 'my file.py')" = 'check|my file.py'
@test 'lint accepts a dotted extension override' "$(invoke lint --extension .py input)" = 'check|input'
@test 'lint reads Python from stdin' "$(invoke lint --extension py)" = 'check|--stdin-filename|tmp.py|-'
for ext in fish zsh
    @test "lint rejects $ext" "$(invoke lint --extension "$ext" input)" = "exit 2
stderr: lint: no linter available for .$ext files"
end
@test 'lint passes TOML files to Tombi' "$(invoke lint config.toml)" = 'lint|config.toml'
@test 'lint reads TOML from stdin' "$(invoke lint --extension .toml)" = 'lint|-'

function cat
    return 23
end
@test 'lint stops before Biome if copying stdin fails' (lint --extension js <input) "$status" -eq 23
@test 'lint removes incomplete JavaScript input' (count *.js) -eq 0

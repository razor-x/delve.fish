source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff
functions --copy print_args tombi
touch config.toml

test_filter_errors lint linter
@test 'lint preserves spaces in filenames' "$(invoke lint 'my file.py')" = 'check|my file.py'
@test 'lint accepts a dotted extension override' "$(invoke lint --extension .py input)" = 'check|input'
@test 'lint reads Python from stdin' "$(invoke lint --extension py)" = 'check|--stdin-filename|tmp.py|-'
for ext in fish zsh
    @test "lint rejects $ext" "$(invoke lint --extension "$ext" input)" = "exit 2
stderr: lint: no linter available for .$ext files"
end
@test 'lint passes TOML files to Tombi' "$(invoke lint config.toml)" = 'lint|config.toml'
@test 'lint reads TOML from stdin' "$(invoke lint --extension .toml)" = 'lint|-'

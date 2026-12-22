source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_extension_errors fix
expect 1 '' 'usage: fix *' fix first second
expect 2 '' 'fix: fixing .go files requires a filename' fix -e go
expect 0 'check|--fix|my file.py' '' fix 'my file.py'
expect 0 'check|--fix|input' '' fix --extension py input
expect 0 'check|--fix|--stdin-filename|tmp.py|-' '' fix -e .py

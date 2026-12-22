source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_extension_errors lint
expect 1 '' 'usage: lint *' lint first second
expect 0 'check|my file.py' '' lint 'my file.py'
expect 0 'check|input' '' lint -e .py input
expect 0 'check|--stdin-filename|tmp.py|-' '' lint --extension py

source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args ruff

test_extension_errors format
expect 1 '' 'usage: format *' format first second
expect 0 'format|my file.py' '' format 'my file.py'
expect 0 'format|input' '' format -e py input
expect 0 'format|--stdin-filename|tmp.py|-' '' format --extension .py

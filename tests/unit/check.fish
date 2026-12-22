source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args pyright
functions --copy print_args mago

test_extension_errors check
expect 1 '' 'usage: check *' check first second
expect 2 '' 'check: checking .py files requires a filename' check -e py
expect 0 'my file.py' '' check 'my file.py'
expect 0 input '' check --extension .py input
expect 0 'analyse|--stdin-input|/dev/stdin' '' check -e php

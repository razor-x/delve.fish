source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args bpython
touch script.sh

expect 1 '' 'usage: repl *' repl
expect 1 '' 'usage: repl *' repl first second
expect 1 '' 'repl: no file exists named missing.py' repl missing.py
expect 2 '' 'repl: no REPL available for .unknown files' repl unknown
expect 2 '' 'repl: loading a file into a .sh REPL is not supported' repl script.sh
expect 0 --interactive '' repl py
expect 0 --interactive '' repl .py
expect 0 '--interactive|my file.py' '' repl 'my file.py'

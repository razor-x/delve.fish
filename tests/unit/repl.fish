source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args bpython
touch script.sh

@test 'repl requires a file or extension' "$(invoke repl)" = 'exit 1
stderr: usage: repl [EXT | FILE]'
@test 'repl rejects multiple arguments' "$(invoke repl first second)" = 'exit 1
stderr: usage: repl [EXT | FILE]'
@test 'repl rejects missing files' "$(invoke repl missing.py)" = 'exit 1
stderr: repl: no file exists named missing.py'
@test 'repl rejects unsupported extensions' "$(invoke repl unknown)" = 'exit 2
stderr: repl: no REPL available for .unknown files'
@test 'repl rejects loading a shell script' "$(invoke repl script.sh)" = 'exit 2
stderr: repl: loading a file into a .sh REPL is not supported'
@test 'repl accepts a bare extension' "$(invoke repl py)" = --interactive
@test 'repl accepts a dotted extension' "$(invoke repl .py)" = --interactive
@test 'repl loads a file with spaces in its name' "$(invoke repl 'my file.py')" = '--interactive|my file.py'

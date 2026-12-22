source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args clang
touch 'my file.c'

test_file_errors compile compiler
@test 'compile rejects files without an extension' "$(invoke compile input)" = 'exit 1
stderr: compile: cannot compile files missing a file extension: input'
@test 'compile requires a file' "$(invoke compile)" = 'exit 1
stderr: usage: compile FILE'
@test 'compile rejects multiple files' "$(invoke compile first second)" = 'exit 1
stderr: usage: compile FILE'
@test 'compile strips the extension from the output path' "$(invoke compile 'my file.c')" = '--output|my file|my file.c'

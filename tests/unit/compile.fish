source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args clang
touch 'my file.c'

test_file_errors compile
expect 1 '' 'usage: compile FILE' compile
expect 1 '' 'usage: compile FILE' compile first second
expect 0 '-o|my file|my file.c' '' compile 'my file.c'

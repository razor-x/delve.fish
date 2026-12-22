set --prepend fish_function_path (path dirname (command --search fishtape.fish))
set --query argv[1]; or set argv tests/unit/*.fish tests/integration/*.fish
fishtape $argv

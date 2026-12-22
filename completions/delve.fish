for cmd in format lint fix check compile run repl serve
    source (path dirname (path resolve (status filename)))/$cmd.fish
end

complete --command delve --no-files
complete --command delve --condition __fish_use_subcommand --short-option h --long-option help --description 'Show help'
complete --command delve --condition __fish_use_subcommand --arguments format --description 'Format a file or stdin'
complete --command delve --condition __fish_use_subcommand --arguments lint --description 'Report lint issues'
complete --command delve --condition __fish_use_subcommand --arguments fix --description 'Apply automatic lint fixes'
complete --command delve --condition __fish_use_subcommand --arguments check --description 'Check syntax or types'
complete --command delve --condition __fish_use_subcommand --arguments compile --description 'Build an executable or browser bundle'
complete --command delve --condition __fish_use_subcommand --arguments run --description 'Run a file or stdin'
complete --command delve --condition __fish_use_subcommand --arguments repl --description 'Start an interactive session'
complete --command delve --condition __fish_use_subcommand --arguments serve --description 'Serve the current directory over HTTP'
complete --command delve --condition 'not __fish_use_subcommand' --arguments '(__fish_complete_subcommand)'

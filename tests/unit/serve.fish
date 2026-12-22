source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args caddy

@test 'serve requires a value for --listen' "$(invoke serve --listen)" = 'exit 2
stderr: serve: --listen: option requires an argument'
@test 'serve defaults to port 8080' "$(invoke serve)" = '
> http://localhost:8080

file-server|--listen|:8080'
@test 'serve passes the listen address and displays its port' "$(invoke serve --listen 127.0.0.1:9000)" = '
> http://localhost:9000

file-server|--listen|127.0.0.1:9000'

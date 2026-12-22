source (status dirname)/../helpers.fish; or exit 1

functions --copy print_args caddy

expect 2 '' '*serve: --listen:*' serve --listen
expect 0 \n'> http://localhost:8080'\n\n'file-server|--listen|:8080' '' serve
expect 0 \n'> http://localhost:9000'\n\n'file-server|--listen|127.0.0.1:9000' '' serve --listen 127.0.0.1:9000

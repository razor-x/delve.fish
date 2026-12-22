set --local log "$TMPDIR/caddy.log"
timeout 10 fish --no-config --command '
    set --prepend fish_function_path (path resolve functions)
    cd devel-world; or exit 1
    serve --listen 127.0.0.1:0
' >"$log" 2>&1 &
set --local server "$last_pid"

set --local address
for attempt in (seq 100)
    set address (string match --regex --groups-only '"actual_address":"(127\.0\.0\.1:[0-9]+)"' <"$log")
    set --query address[1]; and break
    sleep 0.05
end
@test 'serve listens on an ephemeral loopback port' -n "$address"
if set --query address[1]
    curl --fail --silent --show-error --max-time 3 "http://$address/" >"$TMPDIR/response"
    @test 'serve responds to HTTP requests' "$status" -eq 0
    @test 'serve returns the index from the current directory' (cmp --silent devel-world/index.html "$TMPDIR/response") "$status" -eq 0
end
kill "$server"
wait "$server"

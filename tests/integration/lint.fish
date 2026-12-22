source (status dirname)/../integration.fish; or exit 1

test_lint devel-world/shell/unlinted.sh SC2154 1
test_lint devel-world/shell/unlinted.sh SC2154 1 .bash
test_lint devel-world/shell/unlinted.zsh C006 1
@test 'lint accepts Zsh parameter expansion in files' (lint devel-world/shell/unformatted.zsh) "$status" -eq 0
@test 'lint accepts Zsh parameter expansion on stdin' (lint --extension zsh <devel-world/shell/unformatted.zsh) "$status" -eq 0

test_lint devel-world/clojure/unlinted.clj 'inline def' 2
test_lint devel-world/fish/unlinted.fish 'Missing end' 127
test_lint devel-world/go/unlinted.go S1038 1
test_lint devel-world/lua/unlinted.lua unused_variable 1
test_lint devel-world/php/unlinted.php block-statement 0
test_lint devel-world/python/unlinted.py F401 1
test_lint devel-world/ruby/unlinted.rb Lint/UselessAssignment 1

test_lint devel-world/toml/unlinted.toml 'duplicate key: hello' 1
@test 'lint accepts valid TOML files' (lint devel-world/toml/unformatted.toml) "$status" -eq 0
@test 'lint accepts valid TOML on stdin' (lint --extension toml <devel-world/toml/unformatted.toml) "$status" -eq 0

for fixture in devel-world/{javascript,typescript}/{,react/}unlinted.*
    test_lint "$fixture" noExtraBooleanCast 0
end
for ext in .json .jsonc
    test_lint devel-world/json/unlinted.json noDuplicateObjectKeys 1 "$ext"
end
test_lint devel-world/css/unlinted.css noUnknownProperty 1
test_lint devel-world/graphql/unlinted.graphql useGraphqlNamedOperations 1

# TODO: Re-enable this assertion when Biome accepts clean stdin.
@echo 'SKIP lint accepts clean JavaScript on stdin'
# @test 'lint accepts clean JavaScript on stdin' (lint --extension js <devel-world/javascript/main.js >/dev/null) "$status" -eq 0

source (status dirname)/../integration.fish; or exit 1

function test_repl --argument-names input expression
    set --function output (echo "$expression" | repl "$input")
    @test "repl exits on EOF for $input" "$status" -eq 0
    @test "repl evaluates input for $input" (string match --quiet '*Hello, World!*' $output) "$status" -eq 0
end

test_repl bash 'printf "%s, %s!" Hello World'
test_repl sh 'printf "%s, %s!" Hello World'
echo 'unsetopt zle' >"$TMPDIR/.zshrc"
ZDOTDIR="$TMPDIR" test_repl zsh 'echo Hello, World\!'
set --local --export LEIN_HOME "$TMPDIR"
test_repl clj '(println (str "Hello, " "World!"))'
test_repl fish 'echo Hello, World!'
test_repl devel-world/fish/lib.fish hello_world
for ext in js ts
    test_repl "$ext" 'console.log("Hello, " + "World!")'
end
test_repl devel-world/javascript/lib.js 'helloWorld()'
test_repl devel-world/typescript/lib.ts 'helloWorld()'
test_repl lua 'print("Hello, " .. "World!")'
test_repl devel-world/lua/lib.lua 'hello_world()'
test_repl php 'echo "Hello, " . "World!";'

# TODO: Re-enable these cases when bpython accepts piped input.
@echo 'SKIP Python REPL with and without a file'
# test_repl py 'print("Hello, " + "World!")'
# test_repl devel-world/python/lib.py 'hello_world()'

test_repl rb 'puts "Hello, " + "World!"'
test_repl devel-world/ruby/lib.rb hello_world

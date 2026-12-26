source (status dirname)/../integration.fish; or exit 1

for ext in .sh .bash
    test_rewrite format devel-world/shell/unformatted.sh 'hello_world() {
	echo "Hello, World!"
}' "$ext"
end

test_rewrite format devel-world/shell/unformatted.zsh 'hello_world() {
	local words=(Hello World)
	print -r -- "${(j:, :)words}!"
}'

test_rewrite format devel-world/c/unformatted.c "$(string collect <devel-world/c/main.c)"

test_rewrite format devel-world/clojure/unformatted.clj '(def
  hello_world
  (println "Hello, World!"))'

test_rewrite format devel-world/fish/unformatted.fish 'function hello_world
    echo "Hello, World!"
end'

test_rewrite format devel-world/go/unformatted.go "$(string collect <devel-world/go/main.go)"

test_rewrite format devel-world/lua/unformatted.lua 'function hello_world()
	print("Hello, World!")
end'

test_rewrite format devel-world/markdown/unformatted.md '# Hello, World'

echo '[global]
disable = ["MD018"]' >"$TMPDIR/.rumdl.toml"
echo '#Example

```python
x=1
```

```fish
if true
echo hello
end
```

```unknown
x=1
```' >"$TMPDIR/fences.md"
test_rewrite format "$TMPDIR/fences.md" '#Example

```python
x = 1
```

```fish
if true
    echo hello
end
```

```unknown
x=1
```'
rm -- "$TMPDIR/.rumdl.toml"

test_rewrite format devel-world/php/unformatted.php "$(string collect <devel-world/php/lib.php)"
test_rewrite format devel-world/python/unformatted.py "$(string collect <devel-world/python/lib.py)"

test_rewrite format devel-world/ruby/unformatted.rb "$(string collect <devel-world/ruby/lib.rb)"

test_rewrite format devel-world/toml/unformatted.toml 'hello = "World"'

for lang in javascript typescript
    set --local ext (string sub --length 1 "$lang")s
    test_rewrite format "devel-world/$lang/unformatted.$ext" "$(string collect <"devel-world/$lang/lib.$ext")"
    set --local jsx "devel-world/$lang/react/unformatted.$ext"x
    test_rewrite format "$jsx" "$(string replace '<App/>' '<App />' <"$jsx")"
end

for ext in .yaml .yml
    test_rewrite format devel-world/yaml/unformatted.yaml '---
hello: "World"' "$ext"
end

for ext in .json .jsonc
    test_rewrite format devel-world/json/unformatted.json '{ "hello": "world" }' "$ext"
end

test_rewrite format devel-world/css/unformatted.css 'body {
  color: white;
}'
test_rewrite format devel-world/graphql/unformatted.graphql 'query Hello {
  world
}'
test_rewrite format devel-world/html/unformatted.html '<!doctype html>
<html>
  <head>
    <title>Hello, World!</title>
  </head>
  <body>
    <h1>Hello, World!</h1>
  </body>
</html>'

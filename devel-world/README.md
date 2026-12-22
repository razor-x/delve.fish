# devel-world

Try development tools on individual "Hello, World!" files without setting up a project.

- `main.*` runs from the command line.
- `index.*` runs in the browser.
- `lib.*` defines functions to try in a REPL.
- `unformatted.*` needs formatting.
- `unlinted.*` contains lint issues.
- `unchecked.*` contains errors for a static analyzer to catch.

Run `just --list` here to see the recipes.
They always use [Delve](../README.md) from this checkout.
Running a command directly in Fish uses the version loaded in your session.

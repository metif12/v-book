# Data, Text and Tooling

The remaining official packages: storage, text and crypto helpers, and the tools that make the V ecosystem work.

## Databases and storage

| Package | What it is |
|---|---|
| [sqlite](https://github.com/vlang/sqlite) | SQLite support for V - the database behind the ORM in [Chapter 21](ch21-orm.md) |
| [pg.v](https://github.com/vlang/pg.v) | PostgreSQL driver (`db.pg`), a C-to-V translation of libpq that needs no C library |
| [mongo](https://github.com/vlang/mongo) | The official MongoDB driver |
| [leveldb](https://github.com/vlang/leveldb) | A LevelDB key/value store in pure V |

The built-in drivers (`db.sqlite`, `db.pg`, `db.mysql`) live in `vlib` and work with the ORM; these repositories add the pure-V and platform-specific pieces around them.

## Text, data and crypto

| Package | What it is |
|---|---|
| [markdown](https://github.com/vlang/markdown) | Markdown parsing and rendering in V |
| [pcre](https://github.com/vlang/pcre) / [pcre2](https://github.com/vlang/pcre2) | Perl-compatible regular expressions through the PCRE libraries |
| [msgpack](https://github.com/vlang/msgpack) | MessagePack serialization |
| [libsodium](https://github.com/vlang/libsodium) | Bindings for libsodium (modern cryptography) |
| [viscord](https://github.com/vlang/viscord) | A Discord library |

## Tools and platforms

| Package | What it is |
|---|---|
| [vpm](https://github.com/vlang/vpm) | The package manager behind `v install` |
| [coreutils](https://github.com/vlang/coreutils) | GNU coreutils rewritten in V - a working set of real programs |
| [c2v](https://github.com/vlang/c2v) | C/C++ to V translator, the engine of `v translate` |
| [go2v](https://github.com/vlang/go2v) | Go to V translator |
| [py2v](https://github.com/vlang/py2v) | Python to V translator |
| [vab](https://github.com/vlang/vab) | V Android Bootstrapper - build APKs without the SDK ceremony |
| [macos-app-bundler](https://github.com/vlang/macos-app-bundler) | Turns a binary into a signed `.app` bundle |
| [vls](https://github.com/vlang/vls) / [v-analyzer](https://github.com/vlang/v-analyzer) | Language servers: go-to-definition, completion, type hints |
| [vscode-vlang](https://github.com/vlang/vscode-vlang) | The VS Code extension; other editors have their own repos (`intellij-v`, `v-emacs`, `notepad-plus-plus`) |
| [docs](https://github.com/vlang/docs) | The documentation site generator |
| [rfcs](https://github.com/vlang/rfcs) | Where language changes are proposed and discussed before they are implemented |
| [awesome-v](https://github.com/vlang/awesome-v) | The curated index of everything else |
| [playground](https://github.com/vlang/playground) | The web playground at play.vlang.io |

## Programs written in V

The organization also hosts complete programs that show what the language does at scale: [doom](https://github.com/vlang/doom) (DOOM in V), [vmd](https://github.com/vlang/vmd) (a console emulator), [heroesV](https://github.com/vlang/heroesV) (a game engine), [vorum](https://github.com/vlang/vorum) (forum software) and [coreutils](https://github.com/vlang/coreutils). Reading their source is the closest thing to a large worked example.

## Keeping up

The repositories move; `v up` updates the compiler and its `vlib`, while external packages are updated with `v update` (see [Chapter 7](ch07-03-vpm.md)). The `awesome-v` list has the current state of the ecosystem.

## Next

[Приложение A: Ключевые слова](appendix-a-keywords.md)

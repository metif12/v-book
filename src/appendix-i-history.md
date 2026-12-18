# Appendix I: A History of V

A language is easier to trust when you know where it came from. This appendix
follows V from a side project in 2019 to the 0.5 series, and explains the
decisions that shaped the language you have been learning - and the reasons
behind them.

## Before V: Volt

V grew out of [Volt](https://volt-app.com/), a desktop client for messaging
services that Alexander Medvednikov was building. Writing it in the languages
available at the time meant fighting their build systems, runtimes and
ceremony, so he started designing a language that fit the job: small, fast to
compile, safe by default, and able to talk to C. V was originally meant for
personal use; after the project was mentioned publicly and interest grew, it
was opened up (see the [Wikipedia article](https://en.wikipedia.org/wiki/V_(programming_language))).

The language's stated inspirations are Go first, then Oberon, Swift, Rust,
Kotlin and Python. If you know Go, much of V will look familiar - the
[comparison](https://vlang.io/compare) on the website is about where V
deliberately differs.

## The public launch

The `vlang/v` repository was created on **8 February 2019**. The first public
release, **v0.0.12**, came on **20 June 2019**, under the MIT license, with a
compiler that could already compile itself.

The first months set the pattern that still holds: a small language, a
self-hosted compiler, and a fast release cadence. The changelog records that
by **0.1.7** (27 June 2019) all C code in the compiler and `vlib` had been
replaced with V, the official formatter `vfmt` was being enabled, and CI was
checking that V could compile itself and pass its tests. **0.1.9** brought
Windows support through MinGW-w64.

## A timeline

| Date | Milestone |
|---|---|
| 2019-02-08 | `vlang/v` repository created |
| 2019-06-20 | first public release (v0.0.12) |
| 2019-06/07 | 0.1.x - self-hosting, `vfmt`, CI, Windows via MinGW |
| 2020-12-22 | 0.2 |
| 2022-06-30 | 0.3 - generics, GC options, maps with non-string keys, iOS/Android |
| 2023-07-01 | 0.4 - coroutines, Option as a first-class type, anonymous structs |
| 2024-12-22 | 0.4.9 |
| 2025-12-31 | 0.5 - a major release |
| 2026-03-09 | 0.5.1 |
| 2026-07-12 | 0.5.2 |
| 2026-12-05 | 0.5.3 - the V3 compiler is the default |

The dates come from the GitHub releases; the feature notes from the
`CHANGELOG.md` of the V repository, which records every release back to 0.1.7.

## Decisions and why

### Compile to C

V's main backend emits readable C and lets the system C compiler do the
optimisation. That one decision buys portability to every platform a C
toolchain supports, reuse of decades of compiler work, C interop without a
bridge, and easy debugging - you can read the generated code. Native
backends (`-b native`, amd64 and arm64) and a JavaScript/WASM path grew
beside it, not instead of it.

### No null, no exceptions

V has no null outside `unsafe`, and no exceptions. A missing value is `?T`
(Option) and a failure is `!T` (Result), and the compiler requires both to be
handled. The reason is local reasoning: a function signature says what can
fail, and nothing unwinds the stack behind your back. Chapter 9 teaches the
model.

### Immutable by default

Variables, structs and function arguments are immutable unless marked `mut`.
The cost is a keyword; the benefit is that most of the program cannot change
under you, which is what makes large codebases easier to maintain and makes
concurrency less frightening.

### Memory management as a spectrum

Rather than pick one memory model, V lets you move along a spectrum: the
default tracing GC for convenience, `-autofree` to let the compiler insert
frees (still experimental), `-gc none` for manual control, `-prealloc` for
arenas, and optional `-ownership` checking for Rust-like move checking. The
reason is that a CLI tool, a web server and a kernel have different needs.
Chapter 18 covers each mode.

### A small language with one style

`vfmt` is the official formatter and there is exactly one style. A small
language plus one format means code from strangers looks familiar - the
maintainability goal from the homepage expressed as a tool.

### The V3 compiler

The largest recent decision was to rewrite the compiler's front end and
checker as **V3**. The motivation was speed and memory: the project's
announcements in 2026 reported a flat AST using about 15 times less RAM,
then a compiler that could build itself, veb, the graphics libraries and a
growing share of the test suite. V3 became the default on Linux and macOS in
August 2026 and on every operating system in September 2026. V 0.5.3 shipped
it as the only compiler and removed the 0.5.2 compatibility fallback and the
`-new-compiler` flag.

### Tools as part of the language

V ships its formatter, test runner, documentation generator, profiler,
package manager and language server (VLS, written in V). The 0.5 series added
tooling for coding agents: the compiler speaks the Model Context Protocol
(`v mcp`), and it ships agent skills (`v skills`). Chapter 19 covers both.

## The people

V is created and led by **Alexander Medvednikov** (`medvednikov` on GitHub).
It is not a one-person project: GitHub counted **397 contributors** to the
main repository at the end of 2026, from many countries. By commit count the
most active have been `spytheman`, `yuyi98`, `felipensp`, `joe-conigliaro`,
`metif12`, `ttytm`, `larpon`, `Delta456` and `kbkpbot` - maintainers of the
compiler, the standard library and the tooling.

Around the repository sits a community that writes documentation, translates
the website and this book, reports bugs and answers questions. The official
mascot is **Veasel** - a V-shaped weasel (the name is V + weasel).

## The community

Development, questions and design discussions happen in the open: GitHub
issues and pull requests, GitHub Discussions, and the Discord server
(`discord.gg/vlang`) with channels for the compiler, syntax, ideas, the web
framework and each backend. Talks and articles have introduced V at
conferences and in print since 2019; the project has appeared on the TIOBE
index since 2025.

## Sources

- [V (programming language)](https://en.wikipedia.org/wiki/V_(programming_language))
  on Wikipedia (text under CC BY-SA 4.0; used here for facts, not quoted)
- The [`vlang/v`](https://github.com/vlang/v) repository: creation date,
  releases, contributors and commit history
- The V repository's `CHANGELOG.md`, `ROADMAP.md` and `doc/docs.md`
- The V Language Discord server (`discord.gg/vlang`), `#announcements`
  (read December 2026; summarized here without usernames)
- [vlang.io](https://vlang.io) and [docs.vlang.io](https://docs.vlang.io)

The compiler is the final authority on what V is; this appendix is the story
of how it got there.

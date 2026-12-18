# V's Philosophy and Goals

V describes itself in one sentence: *simple, fast, safe, compiled - for
developing maintainable software*. That sentence is a design brief, and most of
the language's rules follow from it. Knowing the brief makes V easier to learn:
when a rule looks unusual, there is usually a reason you can name.

## Simple

V aims to be a small language you can learn in a weekend and keep in your head.
In most cases there is only one way to do something, so code written by
strangers looks familiar:

- No inheritance, no exceptions, no null (outside `unsafe`), no undefined
  values.
- One official style, enforced by `v fmt` - there is nothing to argue about.
- A small set of keywords and operators (see [Appendix A](appendix-a-keywords.md)
  and [Appendix B](appendix-b-operators.md)).
- Generics, sum types and compile-time code are there, but they are written
  plainly.

The goal is not minimalism for its own sake. A smaller language is easier to
read, easier to teach, and easier to keep stable.

## Fast

Fast means two things in V:

- **Fast compilation.** The compiler is written in V and built to compile
  itself and ordinary projects quickly. That is why the edit-run loop feels
  instant and why `v run` is used throughout this book.
- **Fast programs.** V compiles to readable C by default, so the C toolchain
  does the heavy optimisation, and a V program gets the same performance as
  equivalent C. There is no runtime to install: a web server is one small
  binary.

## Safe

Safety in V is mostly about defaults:

- Variables and structs are immutable unless you mark them `mut`.
- Function arguments are immutable unless the caller writes `mut`.
- Arrays and strings are bounds-checked.
- There is no null. A value that may be missing is `?T`, and one that may fail
  is `!T` - and the compiler makes you handle both.
- Sum types plus `match` make "one of these shapes" explicit.

These choices cost a little typing and save a class of bugs. Chapter 9 covers
the error model; Chapter 4 covers memory and ownership.

## Maintainable

Maintainability is the goal the other three serve: code that is easy to change
years later. V pursues it with a standard format, a compact language, built-in
tests (`_test.v` files with `assert`), documentation generated from doc
comments, and a standard library that covers everyday work. A project is a
`v.mod` and a tree of `.v` files - no build system to reconstruct.

## The trade-offs

A philosophy is also what a language refuses to do. V's choices are pragmatic
rather than purist:

- **Memory management is a choice.** The default is a tracing GC, but
  `-autofree`, `-gc none`, `-prealloc` and optional `-ownership` checking let
  you move along the spectrum from convenience to control (Chapter 18).
- **C is a feature.** V compiles to C and talks to C without ceremony, so it
  reuses decades of toolchains and libraries instead of hiding them.
- **Pragmatism over purity.** Features land when they are ready, and the
  project says so rather than pretending otherwise. V is pre-1.0: the language
  still changes, and the compiler is always the final authority.
- **Compatibility with a purpose.** The V 0.5 series kept old programs working
  where it could while the V3 compiler became the default, and removed old
  spellings only when a replacement was established.

## The goals

The project's stated goals, in short:

- A language for **maintainable software** that is also pleasant to write.
- **Fast compilation** and **fast programs** without a heavy runtime.
- **Safety by default**, with an escape hatch (`unsafe`) when the machine
  demands it.
- **C interop** and **cross-compilation** as first-class features, so one
  codebase can ship everywhere.
- **Tools included**: formatter, test runner, documentation, profiler, package
  manager, and now the agent tooling in
  [Chapter 19](ch19-tooling.md).

The project tracks what remains before 1.0 in its
[roadmap](https://github.com/vlang/v/blob/master/ROADMAP.md), and the release
notes are on [vlang.io](https://vlang.io).

## How this shows up in the book

You will meet the philosophy as concrete rules. When a chapter explains *why*
V does something a certain way - why errors are values, why `mut` is explicit,
why the memory model has several modes - it is usually one of these four
pillars showing through.

If you want the official wording rather than this summary, read the V
documentation at [docs.vlang.io](https://docs.vlang.io) and the language's
homepage at [vlang.io](https://vlang.io).

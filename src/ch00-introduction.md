# Introduction

*The V Programming Language Book* is a comprehensive guide to the [V programming language](https://vlang.io) — a simple, fast, safe, compiled language for building maintainable software.

## What V is

V is a small statically typed language that compiles to native binaries through C (and to JavaScript or native machine code with a flag). It is designed to be learned in a weekend and still used for real systems: web servers, command-line tools, compilers.

- **Simple** - one way to write most things, no inheritance, minimal ceremony.
- **Fast** - the compiler is quick, and programs run as fast as their C.
- **Safe** - no null by default (`?T` and `!T` instead), immutable variables by default, bounds-checked arrays.
- **Maintainable** - a small language with a rich standard library.

## Who this book is for

Both kinds of readers:

- **New to programming or to V** - read the chapters in order and stop before the *Going deeper* sections.
- **Experienced programmer** - every page is also a reference: skip to the tables, the *Going deeper* sections and the appendices.

No V knowledge is assumed. Experience with any other language makes the early chapters quick.

## How to use this book

The book is organized into parts:

- **Part I: Getting Started** - install V, write your first program, understand project structure.
- **Part II: Common Programming Concepts** - variables, types, functions, control flow, memory, structs, enums, modules, collections, error handling.
- **Part III: Intermediate V** - generics, testing, concurrency, web development, C interop, advanced features, tooling, and complete projects.
- **Appendices** - keyword, operator and syntax references, the standard library map, exercises and translations.

Each chapter builds on the previous ones, but each page also stands alone when you need to look something up.

## Code examples

Every V code block in this book is compiled and run automatically in CI:

- `v` blocks are compiled and run.
- `v ignore` blocks are not compiled (pseudocode or incomplete examples).
- `v no_run` blocks are compiled but not run (examples that would block or need input).
- `output` blocks show exactly what the block above prints - and CI fails if the program and the shown output ever disagree.

## Versions and accuracy

This book is written against **V 0.5.x** (0.5.3 during this revision). Features added in the 0.5 series are marked as such. V is still pre-1.0, so small details can change - every claim here was checked against the compiler, and when something looks different on your machine, the compiler is the source of truth.

## Translations

This book is available in 16 languages. See [Appendix F](appendix-f-translations.md) for the full list.

## Contributing

This book is a community project. See [the GitHub repository](https://github.com/metif12/v-book) for how to contribute.

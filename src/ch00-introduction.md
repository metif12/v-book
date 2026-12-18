# Introduction

*The V Programming Language Book* is a comprehensive guide to the [V programming language](https://vlang.io) — a simple, fast, safe, compiled language for building maintainable software.

## What V is

V is a small statically typed language that compiles to native binaries through C (and to JavaScript or native machine code with a flag). It is designed to be learned in a weekend and still used for real systems: web servers, command-line tools, compilers.

- **Simple** - one way to write most things, no inheritance, minimal ceremony.
- **Fast** - the compiler is quick, and programs run as fast as their C.
- **Safe** - no null by default (`?T` and `!T` instead), immutable variables by default, bounds-checked arrays.
- **Maintainable** - a small language with a rich standard library.

## Where to start

The [Preface](preface.md) explains who the book is for, the reading paths and
the code example conventions. In short: read the chapters in order, run the
examples, and treat every page as a reference you can come back to.

## V's philosophy in one page

V's design follows four words - simple, fast, safe, maintainable. The page on
[V's Philosophy and Goals](v-philosophy.md) unpacks them and explains the
trade-offs behind the language rules you are about to learn.

## Versions and accuracy

This book is written against **V 0.5.x** (0.5.3 during this revision). Features added in the 0.5 series are marked as such. V is still pre-1.0, so small details can change - every claim here was checked against the compiler, and when something looks different on your machine, the compiler is the source of truth.

## Translations

This book is available in 16 languages. See [Appendix F](appendix-f-translations.md) for the full list.

## Contributing

This book is a community project. See [the GitHub repository](https://github.com/metif12/v-book) for how to contribute.

# Preface

This book teaches the V programming language by building programs, one small
idea at a time. It is written for people who learn by doing: every concept
arrives with code you can run.

## Who this book is for

Two kinds of readers:

- **New to V** - read the chapters in order, run the examples as you meet them,
  and stop before the sections marked *Going deeper* on a first pass.
- **Experienced programmer** - every page also works as a reference. Skip to
  the tables, the *Going deeper* sections and the appendices, and come back for
  the chapters that are new to you.

No V knowledge is assumed. Experience with any other language - especially Go,
C, Rust or Python - makes the early chapters quick, but the language rules are
explained from the start.

## How this book is organized

The book has four parts:

- **Part I: Getting Started** - install V, write your first program, and learn
  the shape of a V project.
- **Part II: Common Programming Concepts** - variables, types, functions,
  control flow, memory, structs, enums, modules, collections and error handling.
- **Part III: Intermediate V** - generics, testing, concurrency, web
  development, C interop, tooling, and complete projects.
- **Appendices** - keyword, operator and syntax references, the standard
  library map, exercises, a history of V, and translations.

Chapters build on each other, but each page stands alone when you need to look
something up. The [V Roadmap](roadmap.md) turns the book into a path: it names
the order to read things in and the projects to build along the way.

## How to read a page

A few conventions repeat across every chapter:

- **Tables** summarise the rules a page just explained.
- **Going deeper** sections cover details you can skip on the first read.
- **Common mistakes** lists the errors that actually happen, and the fix.
- **Exercises** at the end of a page are optional practice.
- **Next** links to the page that follows.

## Code examples

- `v` blocks are complete V programs you can run.
- `v ignore` blocks are pseudocode or incomplete examples - not meant to run.
- `v no_run` blocks are complete but would block or need input, so they are
  shown without being run.
- `output` blocks show exactly what the block above prints.

Shell commands appear in `bash` blocks; they are for your terminal. To run an
example yourself, put it in a file and run it:

```bash
v run main.v
```

This book is written against **V 0.5.x** (0.5.3 during this revision), and
features added in the 0.5 series are marked as such. V is still pre-1.0, so
small details can change - when something looks different on your machine, the
compiler is the source of truth.

## Using the website

The book is also a website. The left sidebar is the table of contents,
`Ctrl`/`Cmd`+`K` (or `/`) opens search, and the theme follows your system until
you pick light, sepia, dim or dark. The language menu keeps you on the same page
when a translation exists, and the site works offline once you have opened it.

## Translations

This book is available in 16 languages besides English. See
[Appendix F](appendix-f-translations.md) for the list and the state of each one.

## Contributing

Corrections, new exercises and translation help are welcome. See
[Appendix J](appendix-j-how-this-book-is-made.md) for how the book is built and
where the source lives.

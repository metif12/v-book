# Chapter 2: Building a Project

A program is more than one file. A V project has a folder layout, a manifest, a formatter and tests - and `v` gives you all four. This chapter sets up the workflow you will use for every project afterwards.

## What you will learn

- [Project Structure](ch02-01-project-structure.md) - folders, modules and the entry point.
- [v.mod](ch02-02-vmod.md) - the project manifest and its dependencies.
- [Formatting with v fmt](ch02-03-formatting.md) - one canonical style, written by the tool.
- [Testing with v test](ch02-04-testing.md) - tests that run with one command.

## A taste

`v init` scaffolds a project in the current directory. Its `main.v` is the program you already know:

```v
module main

fn main() {
    println('Hello World!')
}
```
```output
Hello World!
```

Then the four commands of the chapter:

```bash
v run .        # run the project
v fmt -w .     # format it
v test .       # run its tests
v mod graph    # inspect its dependencies
```

## How to read this chapter

- **New to V:** follow the four pages in order - they build on each other.
- **Coming from another language:** the interesting differences are V's module-per-directory rule and the absence of a package manager file beyond `v.mod`.
- **Setting up a new project:** the reference tables in [Project Structure](ch02-01-project-structure.md) and [v.mod](ch02-02-vmod.md) are all you need.

## Summary

You now have a project that runs, formats and tests itself. The next chapter is the language itself.

## Next

[Chapter 3: Common Concepts](ch03-common-concepts.md)

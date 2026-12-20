# Chapter 3: Common Concepts

This is the language core: the concepts every V program uses. Each section is a full page, so you can read the chapter in order or jump to one topic.

## What you will learn

- [Variables and Mutability](ch03-01-variables.md) - `:=`, `mut`, shadowing rules, constants.
- [Data Types](ch03-02-data-types.md) - integers, floats, booleans, strings, runes, conversions.
- [Functions](ch03-03-functions.md) - parameters, return values, variadics, functions as values.
- [Comments](ch03-04-comments.md) - line and block comments.
- [Control Flow](ch03-05-control-flow.md) - `if`, `for`, `match`.
- [Variables and Types](ch03-06-by-example-variables-and-types.md)
- [Flow of Control](ch03-07-by-example-flow-of-control.md)

## A taste

Everything in this chapter appears in one short program: a function, a loop, a
condition and string interpolation.

```v
fn classify(n int) string {
    if n < 0 {
        return 'negative'
    }
    if n == 0 {
        return 'zero'
    }
    return 'positive'
}

fn main() {
    for n in [-1, 0, 1] {
        println('${n}: ${classify(n)}')
    }
}
```
```output
-1: negative
0: zero
1: positive
```

## How to read this chapter

- **New to V:** read the pages in order. Stop before a *Going deeper* section if it feels heavy and come back later.
- **Looking something up:** each page ends with reference tables and a mistakes table - jump straight to those.
- **Advanced:** the *Going deeper* sections cover compiler behaviour, edge cases and performance.

## Summary

After this chapter you can read and write small V programs. The next chapter explains what happens to their memory.

## Next

[Chapter 4: Ownership and Memory](ch04-ownership-and-memory.md)

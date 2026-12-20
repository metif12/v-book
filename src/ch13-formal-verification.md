# Chapter 13: Formal Verification and V

## In this chapter

- [The Idea](ch13-01-the-idea.md)
- [Types and Exhaustiveness](ch13-02-types-and-exhaustiveness.md)
- [Guards and Invariants](ch13-03-guards-and-invariants.md)
- [Designing for Verification](ch13-04-designing-for-verification.md)

## Reference

| You want | V gives you |
|---|---|
| A property for all values of an enum | Exhaustive `match` |
| No null crashes | `?T` |
| Handled errors | `!T` |
| A compile-time precondition | `$if` + `$compile_error` |
| A run-time invariant | `assert` |
| A move checked statically | `-ownership` |
| A race found while testing | `-race` |

## Exercises

1. Write a `match` over an enum of three shapes and add a fourth variant - read the compiler error.
2. Write a generic function whose `$else` branch calls `$compile_error`, and try to instantiate it with `bool`.
3. Add an `assert` to a function that computes a maximum, and explain what input would break it.

## Next

[Chapter 14: Concurrency](ch14-concurrency.md)

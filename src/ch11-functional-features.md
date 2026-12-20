# Chapter 11: Functional Features

V is not a functional language, but it borrows the parts that make code
shorter: functions are values, they can be passed to other functions, and they
can carry variables from the scope where they were written.

## In this chapter

- [Functions as Values](ch11-01-functions-as-values.md)
- [Closures](ch11-02-closures.md)
- [Array Methods and Sorting](ch11-03-array-methods-and-sorting.md)
- [Function Types](ch11-04-function-types.md)
- [Functions and Closures](ch11-05-by-example-functions-and-closures.md)

## Going deeper

- There is no `reduce` on arrays - use a loop or your own helper.
- The capture list is mandatory: using an outer variable without listing it is a compile error.
- Captures are copies, so to share state capture something reference-like (an array or a map) or use a struct with methods.
- Function types work as parameters, struct fields and return types - that is how callbacks are built.
- A closure's captured values live as long as the closure itself, even after the function that created it returns.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Using an outer variable without listing it | Compile error: must be explicitly listed as inherited variable | Write `fn [x] () { ... }` |
| Expecting a capture to write back | The outer variable is unchanged | Return the value, or capture a shared container |
| Calling `nums.reduce(...)` | Unknown function | Use a loop |
| Comparator takes `int` instead of `&int` | Type mismatch | Use `fn (a &int, b &int) int` |

## Reference

| Form | Meaning |
|---|---|
| `fn (int) int` | A function type |
| `fn (x int) int { ... }` | An anonymous function |
| `fn [x, mut y] () { ... }` | A closure with captures |
| `arr.map(fn (x T) U { ... })` | Transform each element |
| `arr.filter(fn (x T) bool { ... })` | Keep matching elements |
| `arr.any(...)` / `arr.all(...)` | Does one / do all match |
| `arr.sort_with_compare(fn (a &T, b &T) int)` | Custom ordering |

## Exercises

1. Write `fn apply_all(xs []int, f fn (int) int) []int` that maps `f` over the array.
2. Build a counter closure and explain why the outer variable does not change.
3. Sort an array of strings by length with `sort_with_compare`.

## Next

[Chapter 12: Advanced Features](ch12-advanced-features.md)

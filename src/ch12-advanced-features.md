# Chapter 12: Advanced Features

Most of V is ordinary code: values, functions, control flow. This chapter is
about the layer above that - the parts of the language that run while the
program is still being compiled. Attributes tell the compiler something about a
declaration, `$if` and `$for` decide what the program will contain, and operator
overloading and compile-time reflection let a type describe itself. Used well,
they remove duplication and cost nothing at run time.


## In this chapter

- [Attributes](ch12-01-attributes.md)
- [Compile-time Conditions](ch12-02-compile-time-conditions.md)
- [Compile-time Loops](ch12-03-compile-time-loops.md)
- [Operator Overloading](ch12-04-operator-overloading.md)

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `@[if debug]` on a function that returns a value | Compile error: only functions that do NOT return values can have `@[if debug]` tags | Return through a parameter, or move `$if` into the body |
| `$for x in some_array` | The body silently never runs - `$for` is not a run-time loop | Use a normal `for` for arrays |
| `println('${u.$(field.name)}')` | Parse error: unexpected token `${`, expecting name | Read it into a local: `value := u.$(field.name)` |
| Defining `>` or `!=` | Compile error: they are auto generated from `==` and `<` | Define `==` and `<` instead |
| Calling an `@[unsafe]` function outside `unsafe` | Warning: must be called from an `unsafe` block | Wrap the call in `unsafe { }` |
| `$if sizeof(int) == 1` | Compile error: cannot evaluate the condition at compile time | Use a run-time `if`, or `$compile_error` inside a supported `$if` |

## Reference

### Attributes

| Attribute | Effect |
|---|---|
| `@[deprecated]` | Warn where the declaration is used |
| `@[deprecated: 'reason']` | Same, with the reason in the warning |
| `@[inline]` / `@[noinline]` | Ask the C compiler to inline (or not inline) a function |
| `@[unsafe]` | Mark a function unsafe; callers are warned outside `unsafe` |
| `@[if flag]` | Compile the declaration only when `flag` holds; functions must return nothing |
| `@[direct_array_access]` | Trust the programmer's array indexes in the function, skipping bounds checks |
| `@[heap]` | Always allocate the struct on the heap (see [Chapter 4](ch04-ownership-and-memory.md)) |
| `@[packed]` | Pack struct fields without padding (see [Chapter 4](ch04-ownership-and-memory.md)) |

### Compile-time forms

| Form | Meaning |
|---|---|
| `$if cond { } $else { }` | Compile only the matching branch |
| `$if flag ? { }` | Branch on a `-d flag` |
| `$if cond { a } $else { b }` | The same, as an expression |
| `$for field in T.fields` | Unroll over struct fields |
| `$for e in T.values` | Unroll over enum values |
| `$for v in T.variants` | Unroll over sum type variants |
| `$for m in T.methods` | Unroll over methods |
| `$for a in T.attributes` | Unroll over declaration attributes |
| `$for part in 'a/b'.split('/')` | Unroll over a compile-time string split |
| `$d('name', default)` | Read the value of `-d name=value` |
| `$(field.name)` | Access a field by its reflected name |
| `$method(args)` | Call a method by its reflected name |
| `$embed_file(path)` | Embed a file in the executable at compile time |
| `$compile_error('msg')` / `$compile_warn('msg')` | Stop / warn the compilation |

### `$if` conditions

| Condition | True when |
|---|---|
| `windows`, `linux`, `macos` | Building for that OS |
| `x64` | Building for a 64-bit target |
| `debug` | Built with `-g` |
| `test` | Built by `v test` |
| `prealloc` | Built with `-prealloc` |
| `autofree` | Built with `-autofree` |
| `ownership` | Built with `-ownership` |
| `gcboehm` | Using the Boehm collector |
| `vgc` | Using V's own collector |
| `myflag ?` | Built with `-d myflag` |

### Operators you can overload

| Operator | Method form | Notes |
|---|---|---|
| `+ - * / %` | `fn (a T) + (b T) T` | Compound assignment is generated |
| `< ==` | `fn (a T) < (b T) bool` | Generate `> <= >=` and `!=` |
| `[]` | `fn (a T) [] (i int) E` | Index read |
| `[]=` | `fn (mut a T) []= (i int, v E)` | Index write |

## Exercises

1. Write a `@[deprecated: 'use area2']` wrapper around a function, call it, and read the warning.
2. Write `fn sum[T](values []T) T` that only compiles for numeric `T` using `$if T is int { ... } $else $if T is f64 { ... }`.
3. Add a `validate` method that uses `$for field in Config.fields` to reject empty strings, and a `@[json: 'name']` attribute on one field that the loop prints.

## Next

[Chapter 13: Formal Verification and V](ch13-formal-verification.md)

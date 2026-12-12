# Appendix A: Keywords

These 48 words are reserved by the V compiler - you cannot use them as variable, function or type names. Everything else, including words like `string` and `map`, is an ordinary identifier or a builtin type name.

| Keyword | Meaning |
|---|---|
| `as` | Import alias: `import os as system` |
| `asm` | Inline assembly |
| `assert` | Check a condition at run time |
| `atomic` | Declare an atomic variable for concurrent access |
| `break` | Leave a loop or `match` |
| `const` | Compile-time constant |
| `continue` | Skip to the next loop iteration |
| `defer` | Run when the function returns |
| `dump` | Print an expression together with its value (debugging) |
| `else` | Alternative branch |
| `enum` | Enumeration declaration |
| `false` | Boolean false |
| `fn` | Function or method declaration |
| `for` | Loop |
| `global` | The `__global` field section / global access |
| `go` | Start a function in a new goroutine |
| `goto` | Jump to a label |
| `if` | Conditional |
| `import` | Bring a module into the file |
| `in` | Membership test |
| `interface` | Interface declaration |
| `is` | Type test: `x is Type` |
| `isreftype` | Compile-time `$isreftype(...)` check |
| `likely` | Branch hint: usually true |
| `lock` | Lock a `shared` object for writing |
| `match` | Pattern matching |
| `module` | Module declaration |
| `mut` | Allow mutation |
| `nil` | The null pointer |
| `none` | The absent option value |
| `offsetof` | Compile-time `__offsetof(Struct, field)` |
| `or` | Handle an option or result failure |
| `pub` | Export from the module |
| `return` | Leave the function, optionally with a value |
| `rlock` | Lock a `shared` object for reading |
| `select` | Wait on several channel operations |
| `shared` | Data shared between goroutines |
| `sizeof` | Size of a type in bytes |
| `spawn` | Start concurrent work (older form; `go` is current) |
| `static` | Static variable - only in translated or `unsafe` code |
| `struct` | Struct declaration |
| `true` | Boolean true |
| `type` | Type declaration or alias |
| `typeof` | `typeof(x)` - the type of a value at compile time |
| `union` | Union declaration |
| `unlikely` | Branch hint: rarely true |
| `unsafe` | Opt out of the safety checks |
| `volatile` | Memory that hardware or other code can change |

## Groups worth knowing

- **Mutability and visibility:** `mut`, `pub`, `const`.
- **Control flow:** `if`, `else`, `for`, `match`, `break`, `continue`, `return`, `goto`, `defer`.
- **Concurrency:** `go`, `spawn`, `shared`, `atomic`, `lock`, `rlock`, `select`.
- **Types:** `struct`, `enum`, `union`, `interface`, `type`, `fn`, `module`, `import`, `pub`.
- **Low-level escape hatches:** `unsafe`, `asm`, `volatile`, `static`, `global`.
- **Compile-time:** `sizeof`, `typeof`, `offsetof`, `isreftype`, `likely`, `unlikely`.

## Not keywords: the `$` forms

Comptime constructs start with `$` and are not reserved words: `$if`, `$else`, `$for`, `$d`, `$embed_file`, `$env`, `$tmpl`, `$isreftype`, `$offsetof`. They are documented in [Chapter 17: Advanced Features](ch17-advanced-features.md).

## Next

[Appendix B: Operators](appendix-b-operators.md)

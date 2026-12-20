# Chapter 8: Collections

Most programs are mostly collections: a list of rows, a lookup table, a piece
of text. V has three you will use every day - arrays, maps and strings - plus
the standard library modules that extend them. This chapter is the tour; the
next three pages are the reference.

## The basics

### Arrays

```v
fn main() {
    mut nums := [1, 2, 3]
    nums << 4
    println(nums)
    println(nums.len)
    println(nums#[-1])
}
```
```output
[1, 2, 3, 4]
4
4
```

Arrays are ordered and indexable. `<<` appends, `.len` counts, and `#[-1]`
reads from the end. See [Arrays](ch08-01-arrays.md).

### Maps

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Ada']++
    println(ages['Ada'])
    println(ages.len)
    println('Ada' in ages)
}
```
```output
37
1
true
```

Maps are keyed lookup tables. A missing key reads as the value type's zero
value, `in` tests membership, and iteration order is not something to depend
on. See [Maps](ch08-02-maps.md).

### Strings

```v
fn main() {
    s := 'Hello, World!'
    println(s.len)
    println(s.contains('World'))
    println(s.to_upper())
    println(s.split(', '))
}
```
```output
13
true
HELLO, WORLD!
['Hello', 'World!']
```

Strings are immutable UTF-8 text. `.len` counts bytes, indexing yields bytes,
and methods return new strings rather than changing the original. See
[Strings](ch08-03-strings.md).

## The three pages

| Page | Type | Use it for |
|---|---|---|
| [Arrays](ch08-01-arrays.md) | `[]T`, `[N]T` | Ordered sequences, stacks, buffers |
| [Maps](ch08-02-maps.md) | `map[K]V` | Lookup by key, counting, grouping |
| [Strings](ch08-03-strings.md) | `string` | Text, parsing, building output |
| [Collections](ch08-04-by-example-collections.md) | |

## Going deeper

- **All three use `.len`.** It is a field on the value, not a method call.
- **Arrays and maps are reference-like; strings are immutable.** An array or
  map variable points at shared data, so copies need care (`.clone()` when you
  want independence). A string can be shared freely because nobody can change
  it in place.
- **Indexing fails differently.** An array index out of range panics; a map
  key that is missing returns the zero value (or panics with `!`); a string
  index is a byte.
- **`or` is the idiom for "maybe missing".** `m[k] or { default }` for maps,
  `s.index(x) or { -1 }` for option-returning string methods.
- **Recent V: `byte` is gone.** Use `u8` - it is what string indexing returns.
- **Recent V: negative indexing is `a#[-1]`.** Plain `a[-1]` is a compile
  error.
- **Never depend on map order.** Sort keys when the output must be stable.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `a[-1]` | `negative index -1` | `a#[-1]` |
| Expecting `b := a` to copy an array | Both names share the buffer | `a.clone()` |
| `for v in m` over a map | Compile error | `for k, v in m` |
| Printing a map and expecting order | Unspecified order | Sort the keys |
| `s[0]` treated as a character | It is a `u8` byte | `s.runes()[0]` for a rune |
| Treating `s.len` as characters | Bytes, not runes | `s.runes().len` |
| `byte(...)` | `unknown function: byte` | `u8(...)` |

## Reference

| Operation | Array | Map | String |
|---|---|---|---|
| Length | `a.len` | `m.len` | `s.len` (bytes) |
| Read | `a[i]` | `m[k]` (zero if missing) | `s[i]` (`u8`) |
| Write | `a[i] = v` | `m[k] = v` | Not allowed |
| Append | `a << v` | - | `s += t` |
| Membership | `a.contains(v)` | `k in m` | `s.contains(t)` |
| Iterate | `for v in a` | `for k, v in m` | `for r in s.runes()` |
| Copy | `a.clone()` | `m.clone()` | Sharing is safe |

## Exercises

1. Count how many times each word appears in a sentence, using a map.
2. Reverse an array in place without using `reverse_in_place`.
3. Take a string, split it into words, and rebuild it with each word
   capitalised.

## Next

[Chapter 9: Error Handling](ch09-error-handling.md)

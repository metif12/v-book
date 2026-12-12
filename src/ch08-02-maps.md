# Maps

A map is a collection of key/value pairs: each key appears once, and looking a
key up is fast regardless of how many entries the map holds. The type is
`map[K]V`, where `K` is the key type and `V` the value type.

Maps are the right tool when you are counting things, grouping things, or
remembering something under a name. Their iteration order is a detail you
should not build on, and that single fact causes more bugs than everything else
about them combined.

## The basics

```v
fn main() {
    mut ages := map[string]int{}
    ages['Ada'] = 36
    ages['Grace'] = 45
    println(ages['Ada'])
    println(ages.len)
    println(ages['Nobody'])
}
```
```output
36
2
0
```

The first line creates an empty map. Assignment inserts or replaces, `.len`
counts entries, and reading a key that was never set returns the zero value of
`V` - here `0`. That last behaviour is deliberate: it lets a counter be written
as `m[k]++` without a check first.

A literal fills a map in one expression:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    println(prices['book'])
    println(prices.len)
}
```
```output
12
2
```

### Did the key exist?

The zero value makes a missing key indistinguishable from a stored zero. When
that matters, test membership with `in`, or read with `or`:

```v
fn main() {
    ages := {
        'Ada': 36
    }
    println('Ada' in ages)
    println('Alan' in ages)
    println(ages['Alan'] or { -1 })
    println(ages['Ada']!)
}
```
```output
true
false
-1
36
```

`ages['Alan']!` would panic - `V panic: map key does not exist` - because `!`
asserts the key is present. Use `or` when absence is normal, and `!` only when
absence is a bug you want to hear about.

### Writing

Writing needs `mut`. Assigning to an existing key replaces its value:

```v
fn main() {
    mut capitals := map[string]string{}
    capitals['france'] = 'paris'
    capitals['france'] = 'PARIS'
    println(capitals['france'])

    mut counts := map[string]int{}
    counts['a']++
    counts['a']++
    println(counts['a'])
}
```
```output
PARIS
2
```

### Iterating

A map iteration yields a key and a value. You must declare both - use `_` for
the one you do not need:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut total := 0
    for _, price in prices {
        total += price
    }
    println(total)
}
```
```output
14
```

`for v in m` is a compile error: `declare a key and a value variable when
ranging a map`.

**Do not rely on iteration order.** V's docs currently describe insertion
order, but that guarantee is explicitly allowed to change, so never build logic
on which key comes first. When output must be stable, collect the keys and sort
them:

```v
fn main() {
    prices := {
        'book':   12
        'pencil': 2
    }
    mut keys := prices.keys()
    keys.sort()
    for key in keys {
        println('${key}: ${prices[key]}')
    }
}
```
```output
book: 12
pencil: 2
```

### Deleting and clearing

```v
fn main() {
    mut cache := map[string]int{}
    for i in 0 .. 4 {
        cache['k${i}'] = i
    }
    assert cache.len == 4
    cache.delete('k1')
    assert cache.len == 3
    assert 'k1' !in cache
    cache.clear()
    assert cache.len == 0
}
```

## Values of any type

A map value can itself be a collection, which is how grouping and counting are
usually written:

```v
fn main() {
    mut words := map[string][]int{}
    words['a'] << 1
    words['a'] << 2
    println(words['a'])
    println(words.len)
}
```
```output
[1, 2]
1
```

`words['a']` on a missing key reads as an empty array, and `<<` then fills it -
the entry is created by the write. Nested maps behave the same way for writes:

```v
fn main() {
    mut m := map[string]map[string]int{}
    m['a']['b'] = 1
    println(m['a']['b'])
    println(m.len)
}
```
```output
1
1
```

A read of a missing nested key still returns the zero value, so
`m['missing']['x']` is `0`; only a write creates the inner map.

## Maps are references

A map variable points at shared data, and V 0.5.3 does not let you copy that
reference by assignment:

```v ignore
fn main() {
    m := {
        'a': 1
    }
    n := m // error: cannot copy map: call `move` or `clone` method (or use a reference)
}
```

Use `.clone()` for an independent copy, or pass the map to a function:

```v
fn add(mut m map[string]int) {
    m['x'] = 1
}

fn main() {
    mut m := map[string]int{}
    add(mut m)
    println(m.len)
    mut c := m.clone()
    c['y'] = 2
    println(m.len)
    println(c.len)
}
```
```output
1
1
2
```

A map stored in a struct is shared with whoever reads the field:

```v
struct Registry {
mut:
    counts map[string]int
}

fn (mut r Registry) add(word string) {
    r.counts[word]++
}

fn main() {
    mut r := Registry{}
    r.add('the')
    r.add('the')
    r.add('cat')
    println(r.counts['the'])
    println(r.counts.len)
}
```
```output
2
2
```

## Keys

Supported key types include strings, integers, booleans, runes, enums and
floats:

```v
enum Color {
    red
    green
}

fn main() {
    mut by_color := map[Color]int{}
    by_color[.red] = 1
    println(by_color[.red])

    mut by_rune := map[rune]int{}
    by_rune[`a`] = 2
    println(by_rune[`a`])

    mut by_bool := map[bool]string{}
    by_bool[true] = 'yes'
    println(by_bool[true])

    mut by_float := map[f64]int{}
    by_float[1.5] = 3
    println(by_float[1.5])
}
```
```output
1
2
yes
3
```

A struct is not a supported key type:
`map key type 'Key' not supported`. Arrays are accepted as keys in 0.5.3, but
they hash by identity rather than contents - storing under `[1, 2]` and looking
up a fresh `[1, 2]` literal does not find the entry. Use a string, integer or
enum key instead.

## Going deeper

- **Order is a detail you should not depend on.** Today it follows insertion,
  but the docs allow that to change; treat any order as an accident.
- **`keys()` and `values()` follow the map's iteration order**, which you should
  not rely on; sort them before using them for output.
- **Equality compares contents.** `m == n` is true when both maps have the
  same keys and values, including nested values:

  ```v
  fn main() {
      a := {
          'x': 1
      }
      b := {
          'x': 1
      }
      c := {
          'x': 2
      }
      println(a == b)
      println(a == c)
  }
  ```
```output
true
false
```

- **Deleting or inserting while iterating** is easy to get wrong. Collect the
  keys first, then delete or update.
- **`for k, mut v in m` edits the values in place**, which is handy for
  normalising a map:

  ```v
  fn main() {
      mut m := {
          'a': 1
      }
      for _, mut v in m {
          v += 10
      }
      println(m['a'])
  }
  ```
```output
11
```

- **A map lookup is a hash lookup.** Average cost does not grow with the
  number of entries, which is why maps beat scanning an array for membership.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `for v in m` | `declare a key and a value variable when ranging a map` | `for k, v in m` or `for _, v in m` |
| `n := m` | `cannot copy map: call move or clone method` | `m.clone()`, or pass it to a function |
| Depending on map iteration order | The docs allow the order to change | Sort the keys first |
| Treating a missing key as an error | You get the zero value, or a panic with `!` | Use `in` or `or` |
| `m['missing']!` | `V panic: map key does not exist` | Use `or { ... }` |
| Struct as a key | `map key type 'Key' not supported` | Use a string or an enum |
| Array as a key and expecting content equality | Lookup is by identity; a fresh literal misses | Use a string key |
| Writing to a map without `mut` | `` `m` is immutable, declare it with `mut` to make it mutable `` | `mut m := ...` |

## Reference

| Form | Meaning |
|---|---|
| `map[K]V{}` | Empty map |
| `{'a': 1, 'b': 2}` | Literal (type inferred) |
| `m[k]` | Read, zero value when missing |
| `m[k] = v` | Insert or replace (needs `mut`) |
| `m[k]++` | Increment, starting from zero |
| `k in m`, `k !in m` | Membership |
| `m[k] or { default }` | Read with fallback |
| `m[k]!` | Read, panic when missing |
| `m.len` | Number of entries |
| `m.delete(k)`, `m.clear()` | Remove one / all |
| `m.keys()`, `m.values()` | Keys / values (do not rely on order) |
| `m.clone()` | Independent copy |
| `m == n` | Content equality |
| `for k, v in m`, `for k, mut v in m` | Iterate (do not rely on order) |

## Exercises

1. Write `fn invert(m map[string]int) map[int]string`.
2. Write a function that reports the most common word in a slice of strings.
3. Predict what `map[[]int]bool` does when you store under one array and look
   up an equal literal, then verify it and explain the result.

## Next

[Strings](ch08-03-strings.md)

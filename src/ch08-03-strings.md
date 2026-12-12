# Strings

A V string is an immutable sequence of bytes that is expected to hold UTF-8
text. Immutable means you never edit a string in place: you slice it, you build
a new one, or you use a builder. UTF-8 means the byte count and the character
count are not the same thing - a distinction this page keeps returning to.

## The basics

```v
fn main() {
    s := 'Hello'
    println(s.len)
    b := s[0]
    println(b)
    println(typeof(b).name)
    println(s[1..4])
    println(s#[-3..])
    println(s#[..-3])
}
```
```output
5
72
u8
ell
llo
He
```

Three things to notice:

- `.len` is the number of **bytes**, not characters.
- `s[0]` is a `u8` byte, not a one-character string.
- Slicing uses the same range syntax as arrays, with `#` enabling indexes from
  the end: `s#[-3..]` is the last three bytes, `s#[..-3]` drops the last three.

Strings concatenate with `+`, compare with the usual operators, and interpolate
with `${}`:

```v
fn main() {
    mut s := 'abc'
    s += 'def'
    println('joined: ${s}')
    println('abc' < 'abd')
    name := 'V'
    n := 3
    println('hello ${name} ${n + 1}')
}
```
```output
joined: abcdef
true
hello V 4
```

`${...}` takes any expression, including another string literal, and is the
readable alternative to gluing pieces together with `+`.

### Bytes versus runes

`'héllo'` looks like five characters, but `é` is two bytes in UTF-8:

```v
fn main() {
    s := 'héllo'
    println(s.len)
    println(s.runes().len)
    println(s.runes())
    println(s.to_upper())
}
```
```output
6
5
[`h`, `é`, `l`, `l`, `o`]
HÉLLO
```

`runes()` decodes the text into `[]rune`, so its length is the character count.
`to_upper()` is rune-aware too. Indexing and slicing are not: they work on raw
bytes and will happily split a multi-byte character if you give them the wrong
boundary.

### Common methods

```v
fn main() {
    s := 'a,b,c'
    println(s.split(','))
    println(s.split_nth(',', 2))
    println(s.index('b') or { -1 })
    println(s.index('z') or { -1 })
    println(s.contains('b'))
    println(s.count(','))
    println(s.replace(',', '-'))
    println(s.repeat(2))
    println('  hi  '.trim_space())
    println('abc'.reverse())
    println(['a', 'b'].join('-'))
}
```
```output
['a', 'b', 'c']
['a', 'b,c']
2
-1
true
2
a-b-c
a,b,ca,b,c
hi
cba
a-b
```

`index` returns an option, so it is used with `or` (or checked with `if`).
`join` is a method on `[]string`, not on strings. `reverse()` reverses bytes -
fine for ASCII, wrong for text with multi-byte characters.

### Escapes, raw strings, multiline

```v
fn main() {
    println('a\tb')
    println('line1\nline2')
    println(r'raw\n stays')
    println('\x41')
    s := 'multi
line'
    println(s.len)
}
```
```output
a	b
line1
line2
raw\n stays
A
10
```

Single-quoted strings process escapes (`\n`, `\t`, `\\`, `\'`, `\xNN`,
`\uNNNN`). A leading `r` makes a raw string where backslashes are literal. A
string literal may span lines; the newline is part of the string.

### Converting

```v
fn main() {
    println('42'.int())
    println('3.5'.f64())
    println('true'.bool())
    println('nope'.int())
}
```
```output
42
3.5
true
0
```

Conversion is a method on the string, and a string that does not parse yields
the zero value (`0`, `false`, `0.0`) rather than an error. Check the input first
when a bad value must be rejected.

## Building strings

Repeated `s += piece` works, but a builder is the intended tool for assembling
a string in a loop:

```v
import strings

fn main() {
    mut b := strings.new_builder(10)
    b.write_string('Hello')
    b.write_u8(` `)
    b.write_string('builder')
    println(b.str())
}
```
```output
Hello builder
```

`strings.Builder` is a growable byte buffer with `write_string`, `write_u8`,
`write_rune` and friends; `str()` produces the final string. The initial size is
only a hint.

## Going deeper

- **Strings are immutable.** `s[0] = \`x\`` is rejected twice: `s` is immutable,
  and `cannot assign to s[i] since V strings are immutable`. To change text,
  build a new string - a slice, `replace`, or a builder.
- **A slice is a view of the same text.** `s[1..3]` does not change `s`, and
  both values stay valid: because nothing can modify a string in place, sharing
  one between variables is always safe.
- **Slicing does not validate UTF-8.** `'é'[0..1]` is one byte of a two-byte
  character: it compiles, prints garbage, and leaves you with an invalid
  string. Slice on rune boundaries when the text matters.
- **`#` clamps string slices too.** `s#[..-3]` on a short string returns an
  empty string instead of panicking, just like arrays.
- **Rune literals use backticks.** `` `a` `` is a `rune`; `'a'` is a string.
  Comparisons like `for c in s.runes() { if c == `x` { ... } }` mix both.
- **`byte` is gone.** Older V code says `byte`; current V uses `u8`, which is
  what `s[i]` returns.
- **`split` keeps empty fields.** `'a,,b'.split(',')` has three elements,
  including the empty one. Use `split_any` or filter when you mean "skip
  empties".

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| Treating `s.len` as a character count | Wrong count for non-ASCII text | `s.runes().len` |
| Treating `s[i]` as a character | You get a `u8` | Use `s.runes()` or slice a rune's bytes |
| `s[0] = \`x\`` | `V strings are immutable` | Build a new string |
| `.reverse()` on Unicode text | Broken UTF-8 output | Reverse `s.runes()` and join |
| Slicing in the middle of a rune | Invalid UTF-8, garbage output | Slice on rune boundaries |
| Using `index()` as an int | It is an option | `s.index(x) or { -1 }` |
| Adding a number to a string | `cannot use int literal as string` | Interpolate: `'${n}'` |
| Parsing without checking | Invalid input becomes `0` / `false` | Validate, or use `strconv` |

## Reference

| Form | Meaning |
|---|---|
| `'text'`, `r'raw'` | Interpreted / raw literal |
| `\n`, `\t`, `\\`, `\'`, `\xNN`, `\uNNNN` | Escapes |
| `` `a` `` | Rune literal |
| `s.len` | Byte length |
| `s[i]` | Byte at `i` (`u8`) |
| `s[a..b]`, `s#[-3..]` | Byte slice, with from-the-end form |
| `s + t`, `s += t` | Concatenation |
| `'${expr}'` | Interpolation |
| `s.runes()`, `s.bytes()` | `[]rune` / `[]u8` views |
| `s.contains(t)`, `s.starts_with(t)`, `s.ends_with(t)` | Tests |
| `s.index(t)`, `s.last_index(t)` | Optional positions |
| `s.split(d)`, `s.split_nth(d, n)`, `s.rsplit(d)` | Splitting |
| `s.trim_space()`, `s.trim(cutset)` | Trimming |
| `s.to_upper()`, `s.to_lower()`, `s.capitalize()` | Case |
| `s.replace(a, b)`, `s.replace_once(a, b)` | Replacement |
| `s.repeat(n)`, `s.reverse()` | Repetition / byte reversal |
| `s.int()`, `s.f64()`, `s.bool()` | Conversion to zero on failure |
| `[]string.join(sep)` | Join an array of strings |

## Exercises

1. Print the number of characters and the number of bytes in your name, and
   explain the difference.
2. Write a function that reverses a string correctly for Unicode text.
3. Use `strings.Builder` to build the comma-separated string `1,2,3,4,5`
   from a loop.

## Next

[Chapter 9: Error Handling](ch09-error-handling.md)

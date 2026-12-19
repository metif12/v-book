# Compile-time Conditions

`$if` is an `if` that the compiler evaluates and removes. The branch that is
false is not compiled at all, so it may even contain code that only exists on
another platform.

```v
fn main() {
    $if debug {
        println('debug build')
    } $else {
        println('release build')
    }
    $if custom ? {
        println('custom flag set')
    } $else {
        println('no custom flag')
    }
}
```
```output
release build
no custom flag
```

`debug` is the flag `v -g` sets. `custom ?` is a flag of your own: the `?` means
"was `-d custom` passed?", so `v -d custom run main.v` flips that branch. The
same form works for the built-in flags - `$if windows`, `$if x64`,
`$if prealloc`, `$if ownership` - and the full list is in the reference section.

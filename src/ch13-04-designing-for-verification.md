# Designing for Verification

- **Make illegal states unrepresentable.** Prefer a sum type to a struct full
  of flags that can contradict each other.
- **Validate at the boundary, then trust the type.** Parse input once into
  types that cannot be wrong.
- **Assert what you believe.** An `assert` that never fires is documentation;
  one that fires is a bug found early.
- **Test properties, not just examples.** "For every list, sorting twice equals
  sorting once" catches more than one sample.
- **Turn on the checkers you have** (`-ownership`, `-race` for concurrency
  tests).

## What V cannot prove today

- Function contracts and loop invariants.
- The absence of integer overflow - arithmetic wraps silently.
- Data-race freedom - `-race` detects races at run time, it does not prove
  their absence.
- Termination.

## Parse, don't validate

"Validate at the boundary" is easier said than done: a `bool` from a check
carries no information, so the rest of the program can still pass the raw
string around. Parsing returns a type that is already correct:

```v
struct Email {
	address string
}

fn parse_email(text string) !Email {
	at := text.index('@') or { return error('missing @') }
	if at == 0 || at == text.len - 1 {
		return error('incomplete address: ${text}')
	}
	return Email{address: text}
}

fn send(to Email, body string) string {
	return 'to ${to.address}: ${body}'
}

fn main() {
	if e := parse_email('dev@vlang.io') {
		println(send(e, 'hello'))
	}
	bad := parse_email('nope') or {
		println('rejected: ${err}')
		return
	}
	println(bad.address)
}
```
```output
to dev@vlang.io: hello
rejected: missing @
```

`send` takes an `Email`, not a string, so it cannot be called with an address
that was never parsed. The check runs once, at the edge; every function after it
gets the fact for free.

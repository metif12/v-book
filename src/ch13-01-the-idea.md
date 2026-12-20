# The Idea

Testing shows that a property holds for the cases you tried. Formal
verification shows that it holds for **every** execution, by reasoning about
the program as a mathematical object. The usual ingredients are a
specification (preconditions, postconditions, invariants), a model of the
program's semantics, and a tool that proves the specification follows - a type
checker, a model checker, an SMT solver or a proof assistant.

## Where V stands

V has **no formal verifier**: no `requires`/`ensures` contracts, no loop
invariants, no SMT integration, no proof assistant. What it has is a set of
checks that eliminate whole classes of bugs at compile time - lightweight
verification you get without writing a proof:

| Guarantee | Mechanism |
|---|---|
| Every value has a type | Static typing, no implicit conversions |
| No null dereference | `?T` options |
| Failures are handled | `!T` results |
| Closed sets are handled | Sum types and exhaustive `match` |
| No use after move (opt-in) | `-ownership` |
| Type-specific code is valid | `$if` with `$compile_error` |
| Invariants at boundaries | `assert` and tests |

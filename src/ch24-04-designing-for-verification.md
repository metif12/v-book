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

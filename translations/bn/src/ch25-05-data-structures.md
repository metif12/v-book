# Data Structures

Arrays and maps cover most needs, but some algorithms ask for a different shape: the last item in, the first item out, the smallest next, membership without duplicates. `datatypes` is V's standard library of those containers, all generic, so each works with the element type you name.

## The basics

Every container is a generic struct, created empty and then filled:

```v
import datatypes

fn main() {
	mut stack := datatypes.Stack[int]{}
	stack.push(1)
	stack.push(2)
	stack.push(3)
	assert stack.len() == 3
	assert stack.peek()! == 3
	assert stack.pop()! == 3
	assert stack.len() == 2
	assert !stack.is_empty()
	println(stack.array())
}
```
```output
[1, 2]
```

`pop` and `peek` return a result: on an empty stack they raise an error instead of returning garbage.

```v
import datatypes

fn main() {
	mut stack := datatypes.Stack[int]{}
	stack.pop() or { println('empty: ${err}') }
}
```
```output
empty: Stack is empty
```

### Queue: first in, first out

The opposite order, for work that must be handled in arrival order:

```v
import datatypes

fn main() {
	mut queue := datatypes.Queue[string]{}
	queue.push('first')
	queue.push('second')
	queue.push('third')
	assert queue.peek()! == 'first'
	assert queue.pop()! == 'first'
	assert queue.pop()! == 'second'
	assert queue.len() == 1
}
```

### Linked list

A `LinkedList` pushes at either end and inserts by index, which a plain array does only at the end:

```v
import datatypes

fn main() {
	mut list := datatypes.LinkedList[string]{}
	list.push('b')
	list.push('c')
	list.prepend('a')
	assert list.len() == 3
	assert list.first()! == 'a'
	assert list.last()! == 'c'
	assert list.index(1)! == 'b'
	list.insert(1, 'x')!
	assert list.array() == ['a', 'x', 'b', 'c']
}
```

### Min heap: the smallest next

A heap keeps its minimum at the top in `O(log n)` per operation, which is what a priority queue or Dijkstra's algorithm needs:

```v
import datatypes

fn main() {
	mut heap := datatypes.MinHeap[int]{}
	heap.insert(5)
	heap.insert(1)
	heap.insert(3)
	heap.insert(1)
	assert heap.peek()! == 1
	assert heap.pop()! == 1
	assert heap.pop()! == 1
	assert heap.pop()! == 3
	assert heap.pop()! == 5
}
```

For a heap of structs, order them with a custom `compare` function: `datatypes.MinHeap[Task]{compare: compare_tasks}`.

### Set: membership without duplicates

```v
import datatypes

fn main() {
	mut a := datatypes.Set[int]{}
	a.add(1)
	a.add(2)
	a.add(2)
	assert a.len() == 2
	assert a.exists(2)
	assert !a.exists(3)

	mut b := datatypes.Set[int]{}
	b.add(2)
	b.add(3)

	both := a.intersection(&b)
	assert both.len() == 1
	assert both.exists(2)

	all := a.@union(&b)
	assert all.len() == 3

	a.remove(1)
	assert !a.exists(1)
}
```

## Going deeper

The same module holds containers for more specific jobs:

| Type | Use |
|---|---|
| `BTreeMap[K, V]` / `BTreeSet[K]` | Ordered map and set |
| `Trie` | Prefix lookups, autocomplete |
| `UnionFind` | Disjoint sets, cycle detection |
| `SegmentTree` | Range queries with point updates |
| `FenwickTree` | Prefix sums that update |
| `IntervalTree` | Which intervals overlap a point |
| `Rope` | Text edited at arbitrary positions |
| `BiMap` | A map with unique values, searchable both ways |
| `MultiMap` | Several values per key |
| `SlotMap` | Stable handles into a growing arena |
| `RingBuffer` | Fixed-size buffer that overwrites the oldest |
| `Deque` | Push and pop at both ends |

Two rules apply to all of them:

- The element type goes in brackets: `datatypes.Stack[string]{}`. A struct with a custom order takes a `compare` function in its literal.
- Most operations that can fail (`pop`, `peek`, `first`) return a result, so handle them with `or` or propagate with `!`.

## Common mistakes

| Mistake | What happens | Fix |
|---|---|---|
| `stack.pop()` without handling | The error is ignored or the program panics | `or {}` or `!` |
| Using a linked list where an array fits | Slower with more memory | Arrays are cache-friendly; use them first |
| Expecting a heap to be sorted | Only the top is guaranteed | Pop repeatedly to get order |
| A `Set` of structs | Equality is field by field; mutating a stored value confuses the set | Add immutable values |
| Mixing up `Queue` and `Stack` | Wrong processing order | Queue is FIFO, stack is LIFO |

## Reference

| Container | Key methods |
|---|---|
| `Stack[T]` | `push`, `pop()!`, `peek()!`, `len`, `is_empty`, `array` |
| `Queue[T]` | `push`, `pop()!`, `peek()!`, `last()!`, `index(i)!` |
| `LinkedList[T]` | `push`, `prepend`, `pop()!`, `shift()!`, `insert(i, v)!`, `iterator` |
| `MinHeap[T]` | `insert`, `insert_many`, `pop()!`, `peek()!` |
| `Set[T]` | `add`, `remove`, `exists`, `intersection`, `@union`, `is_subset_of` |

## Exercises

1. Use a `Stack` to check whether a string of brackets is balanced.
2. Simulate a printer queue with `Queue[string]` where jobs have names and complete in order.
3. Insert a hundred random numbers into a `MinHeap[int]` and print them sorted by popping.
4. Count the distinct words of a text file with a `Set[string]`.

## Next

[Everyday Modules](ch25-06-everyday-modules.md)

# Structured Concurrency

`spawn` starts one task. `sync.with_task_group` runs a group and joins every task before returning, keeping results in submission order regardless of completion order:

```v
import sync

fn main() {
	results := sync.with_task_group[int](fn (mut group sync.TaskGroup[int]) ! {
		for i in 0 .. 4 {
			id := i
			group.spawn(fn [id] () !int {
				return id * 10
			})!
		}
	})!
	println(results) // [0, 10, 20, 30]
}
```

A failing task cancels the group, and the first error is returned after every task has finished. Tasks observe cancellation through `group.context()` and `check_cancelled()!`; cancellation is cooperative, so a task that ignores it still runs to its end. For manual lifetime management, `sync.new_task_group[int]()` returns a group whose owner must call `wait()` on every path.

## Errors in a group

`with_task_group` cancels the rest of the group when one task fails, runs
everything it started to completion, then returns the first error:

```v
import sync

fn find(id int) !int {
	if id == 2 {
		return error('no item ${id}')
	}
	return id * 10
}

fn main() {
	results := sync.with_task_group[int](fn (mut group sync.TaskGroup[int]) ! {
		for i in 0 .. 4 {
			id := i
			group.spawn(fn [id] () !int {
				return find(id)
			})!
		}
	}) or {
		println('group failed: ${err}')
		return
	}
	println(results)
}
```
```output
group failed: no item 2
```

The tasks that had already finished are discarded: an error from any task
turns the whole group's result into that error.

## Managing a group by hand

`new_task_group` returns a group whose lifetime you own. `spawn` submits a
task, `cancel` asks the running ones to stop, and `wait` joins them and returns
their results in submission order - call it on every path, including errors:

```v
import sync

fn main() {
	mut group := sync.new_task_group[int]()
	for i in 0 .. 3 {
		id := i
		group.spawn(fn [id] () !int {
			return id + 1
		})!
	}
	println(group.wait()!)
}
```
```output
[1, 2, 3]
```

Cancellation is cooperative: a task only stops if it checks. Inside a task,
`group.context()` returns the `TaskContext`, and `ctx.check_cancelled()!`
returns an error once `cancel` has been called - that error is what ends the
task early. A task that never checks runs to completion anyway.

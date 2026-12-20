# Структурированная конкурентность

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

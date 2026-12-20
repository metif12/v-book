# همزمانی ساختاریافته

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

## خطا در یک گروه

`with_task_group` وقتی یک کار شکست می‌خورد بقیهٔ گروه را لغو می‌کند، همهٔ کارهای شروع‌شده را تا پایان اجرا می‌کند و سپس اولین خطا را برمی‌گرداند:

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

کارهایی که قبلاً تمام شده بودند دور ریخته می‌شوند: خطای هر کار، نتیجهٔ کل گروه را به همان خطا تبدیل می‌کند.

## مدیریت دستی یک گروه

`new_task_group` گروهی برمی‌گرداند که عمرش در اختیار شماست. `spawn` یک کار می‌فرستد، `cancel` از کارهای در حال اجرا می‌خواهد که متوقف شوند و `wait` به آن‌ها می‌پیوندد و نتایج را به ترتیب ارسال برمی‌گرداند - در هر مسیری، حتی خطا، آن را صدا بزنید:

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

لغو همکارانه است: یک کار فقط وقتی متوقف می‌شود که بررسی کند. داخل کار، `group.context()` یک `TaskContext` برمی‌گرداند و `ctx.check_cancelled()!` بعد از صدا زدن `cancel` یک خطا برمی‌گرداند - همان خطا کار را زودتر تمام می‌کند. کاری که هرگز بررسی نکند به هر حال تا پایان اجرا می‌شود.

# نوع‌ها و exhaustiveness

یک enum به همراه `match` یک مورد گمشده را به خطای کامپایل تبدیل می‌کند:

```v
enum Color {
	red
	green
	blue
}

fn label(c Color) string {
	return match c {
		.red { 'red' }
		.green { 'green' }
		.blue { 'blue' }
	}
}

fn main() {
	println(label(.red))
}
```
```output
red
```

یک واریانت چهارم اضافه کنید و این تابع دیگر کامپایل نمی‌شود تا هر `match` آن را مدیریت کند. این یک اثبات با ساخت است: کامپایلر برنامه ناقص را رد می‌کند.

## option ها به جای null

سیستم نوع مدیریت مورد گمشده را اجباری می‌کند:

```v
fn find(items []int, target int) ?int {
	for i, item in items {
		if item == target {
			return i
		}
	}
	return none
}

fn main() {
	idx := find([10, 20, 30], 20) or { -1 }
	println(idx)
	missing := find([10, 20, 30], 99) or { -1 }
	println(missing)
}
```
```output
1
-1
```

هیچ راهی برای استفاده از مقدار بدون تصمیم درباره معنای `none` وجود ندارد.

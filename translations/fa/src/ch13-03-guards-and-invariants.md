# guardها و invariantها

`$if` هنگام کامپایل اجرا می‌شود و `$compile_error` یک شرط نقض‌شده را به شکست ساخت تبدیل می‌کند - شکل ساده‌ای از قرارداد روی کد ژنریک:

```v
fn describe[T]() string {
	$if T is int {
		return 'integer'
	} $else $if T is string {
		return 'string'
	} $else {
		$compile_error('describe supports only int and string')
		return ''
	}
}

fn main() {
	println(describe[int]())
	println(describe[string]())
}
```
```output
integer
string
```

## ناورداها با assert

`assert` یک ناوردا را بیان می‌کند که باید همان‌جا که نوشته شده برقرار باشد. در زمان اجرا بررسی می‌شود (و در ساخت‌های `-prod` حذف می‌شود)، بنابراین باگ‌ها را مستند و در مرزها می‌گیرد - اثبات ناوردا نیست.

```v
fn average(xs []int) int {
	assert xs.len > 0
	mut total := 0
	for x in xs {
		total += x
	}
	return total / xs.len
}

fn main() {
	println(average([2, 4, 6]))
}
```
```output
4
```

## بررسی مالکیت

`v -ownership` یک تحلیل ایستای اختیاری است که استفاده از یک مقدار پس از جابه‌جایی‌اش را رد می‌کند - یک استفاده پس از آزادسازی که در زمان کامپایل گرفته می‌شود:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

برای حالت‌ها به [جمع‌آوری زباله](ch04-02-garbage-collection.md) مراجعه کنید.

# کامنت‌ها

کد یک بار برای نویسنده‌اش توضیح می‌دهد. کامنت‌ها دوباره آن را بعداً برای کسی که سرد و بی‌اطلاع می‌خواند توضیح می‌دهند. نحو کامنت V کمینه است و قراردادهای زیر همان‌هایی هستند که کتابخانه استاندارد دنبال می‌کند.

## کامنت‌های خطی

`//` کامنتی را شروع می‌کند که تا انتهای خط ادامه دارد:

```v
fn main() {
	// The discount applies to orders over the threshold.
	threshold := 100
	order := 120
	if order > threshold {
		println('Discount applies')
	}
}
```
```output
Discount applies
```

V کامنت بلوکی ندارد. کامنتی که چهار خط طول می‌کشد نشانه‌ای است که کد به تغییر نام نیاز دارد، یا توضیح باید در README باشد.

## کامنت‌های مستندات

کامنت `//` که مستقیماً بالای یک اعلان قرار می‌گیرد مستندات آن است. `v doc` و `v missdoc` آن را می‌خوانند و همان چیزی است که ویرایشگرها روی hover نشان می‌دهند:

```v
// norm returns the Euclidean length of a point.
fn norm(x f64, y f64) f64 {
	return (x * x + y * y) ** 0.5
}

fn main() {
	println(norm(3, 4))
	assert norm(3, 4) == 5.0
}
```
```output
5.0
```

کامنت‌های مستندات با نام چیزی که مستند می‌کنند شروع می‌شوند، به سوم‌شخص زمان حال: «returns»، نه «Return». توضیح می‌دهند فراخوان چه چیزی می‌گیرد، نه اینکه تابع درونش چطور کار می‌کند.

یک ماژول یک کامنت مستندات دارد، در بالای فایل، بعد از خط `module`:

```v
// Package shapes is this chapter's example, and it computes areas.
module main

// area returns the area of a circle of radius r.
fn area(r f64) f64 {
	return 3.14159 * r * r
}

fn main() {
	println('${area(2):.2f}')
}
```
```output
12.57
```

کامنت ماژول بین خط `module` و اولین اعلان می‌نشیند و ماژول را به عنوان یک کل توصیف می‌کند نه یک تابع خاص.

> **نکته**
> در فایل `module main` کامنت مستندات بالای `fn main` توصیف خود برنامه است، پس آن را به یک جمله محدود کنید.

## علامت‌گذاری کار ناتمام

کامنت `TODO` یا `FIXME` یادداشتی برای خواننده بعدی است و ویرایشگرها زیرش خط می‌کشند:

```v
fn main() {
	// TODO: move this constant into the config module.
	limit := 50
	// FIXME: overflow for very large batches.
	mut total := 0
	for i in 1 .. limit {
		total += i
	}
	println(total)
}
```
```output
1225
```

آن‌ها را کنار خطی که توصیف می‌کنند نگه دارید و دلیل را هم بنویسید — «TODO: support negative widths (#42)» یک وظیفه است، «TODO» یک تزیین.

## کامنت‌هایی که جایشان را توجیه می‌کنند

کامنت مفید «چرا» را می‌گوید، چون کد از قبل «چه» را گفته است:

```v
fn main() {
	// A retry delay that grows with the attempt keeps the service from
	// hammering a dependency that is already struggling.
	for attempt in 1 .. 5 {
		delay_ms := 100 * (1 << (attempt - 1))
		println('attempt ${attempt} waits ${delay_ms} ms')
	}
}
```
```output
attempt 1 waits 100 ms
attempt 2 waits 200 ms
attempt 3 waits 400 ms
attempt 4 waits 800 ms
```

خواننده بعدی می‌بیند که تأخیر دو برابر می‌شود. نمی‌بیند که این عمدی است.

## تمرین‌ها

1. کامنتی را که کد را تکرار می‌کند (`i++ // increment i`) بردارید و حذفش کنید. تکرار کنید تا چیزی کد را تکرار نکند.
2. برای تابعی که قبلاً نوشته‌اید یک کامنت مستندات به سبکی که `v doc` انتظار دارد بنویسید.
3. `v doc` را روی ماژولی که مال خودتان است اجرا کنید و بررسی کنید هر اعلان صادرشده کامنت دارد.

# سلام، دنیا!

هر برنامه V جایی شروع می‌شود. این صفحه تمام آیین آن است، با مثال - برای متن توضیحی [سلام، دنیا!](ch01-02-hello-world.md) را ببینید.

## کوچک‌ترین برنامه

```v
fn main() {
	println('Hello, World!')
}
```
```output
Hello, World!
```

`main` نقطه ورود است، و `println` یک خط به خروجی استاندارد می‌نویسد.

## مقادیر در خط

درون‌یابی رشته از `${...}` داخل کوتیشن‌های تک استفاده می‌کند:

```v
fn main() {
	name := 'V'
	println('Hello, ${name}!')
	println('2 + 3 = ${2 + 3}')
}
```
```output
Hello, V!
2 + 3 = 5
```

## کامنت‌ها

```v
// A comment on its own line.
fn main() {
	/* A block comment
	   can span lines. */
	println('still runs') // and one at the end of a line
}
```
```output
still runs
```

## دستورها به ترتیب اجرا می‌شوند

آکولادها دستورها را گروه می‌کنند، نقطه‌ویرگول وجود ندارد، و `main` آن‌ها را از بالا به پایین اجرا می‌کند:

```v
fn main() {
	println('first')
	println('second')
}
```
```output
first
second
```

## بعدی

با [متغیرها و انواع](by-example-02-variables-and-types.md) ادامه دهید، یا برای داستان کامل [فصل ۱: شروع کار](ch01-getting-started.md) را بخوانید.

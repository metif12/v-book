# Guards and Invariants

`$if` کمپائل ہوتے وقت چلتا ہے، اور `$compile_error` توڑی گئی شرط کو
بلڈ ناکامی میں بدل دیتا ہے - جنرک کوڈ پر معاہدے کی سادہ شکل:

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

## assert سے انویریئنٹس

`assert` ایسا انویریئنٹ بیان کرتا ہے جو جہاں لکھا ہے وہاں پورا ہونا چاہیے۔ یہ رن ٹائم پر جانچا جاتا ہے (اور `-prod` بلڈز میں ہٹا دیا جاتا ہے)، اس لیے یہ حدود پر بگز کی دستاویز کرتا اور پکڑتا ہے - یہ انویریئنٹ ثابت نہیں کرتا۔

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

## ملکیت کی جانچ

`v -ownership` اختیاری جامد تجزیہ ہے جو کسی قدر کو منتقل ہونے کے بعد استعمال کرنے کو رد کرتا ہے - use-after-free جو کمپائل ٹائم پر پکڑا جائے:

```v ignore
fn main() {
	s1 := 'hello'.to_owned()
	s2 := s1          // s1 is moved into s2
	println(s1)       // error: use of moved value
}
```

موڈز کے لیے [گاربيج کلکشن](ch04-02-garbage-collection.md) دیکھیں۔
